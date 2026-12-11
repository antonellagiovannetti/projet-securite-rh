---
audience: equipe
maturity: brouillon
maturity_note: "À valider par le RSSI et le DPO fictifs après examen des droits effectifs, des flux réseau et du contenu de l'export."
owner: "Équipe Data — Groupe 2"
ia: "ChatGPT a aidé à analyser incident.sqlite, vérifier les comptages SQL, rédiger la chronologie, les constats et les recommandations ; l'équipe doit valider les conclusions."
---

# 11 — Enquête complète sur l'incident du 11 décembre 2026

**Projet :** Noria Logistique — Pipeline décisionnel RH  
**Source principale :** `incident.sqlite` (tables `silver_data_access_log` et `comptes`) ; fichiers CSV et journal brut équivalents.  
**Méthode :** requêtes rejouables dans `investigation_incident_groupe_2.sql`.  
**Référence horaire :** toutes les heures mentionnées ci-dessous sont en **heure de Paris (UTC+1 en décembre)**.

## 1. Contexte et conclusion de l'enquête

Le **vendredi 11 décembre 2026 à 08 h**, le RSSI reçoit une alerte concernant un volume sortant inhabituel. Nous avons analysé le journal d'accès couvrant le **16 novembre au 10 décembre 2026**, rapproché les comptes de leur usage déclaré dans l'annuaire et comparé les opérations suspectes à notre politique de moindre privilège.

**Conclusion principale :** le compte de service **`svc_airflow`**, normalement destiné aux traitements Airflow nocturnes, a été associé à **13 opérations depuis deux adresses hors du réseau interne**. Une de ces opérations est un **EXPORT de 18 000 lignes** sur `dw_rh.remuneration` le **10 décembre à 03 h 47**, suivi à **03 h 52** d'un `DELETE` visant le journal avec **0 ligne touchée**. Il s'agit d'une **suspicion sérieuse d'utilisation non autorisée ou de compromission du compte**, et non de la preuve de l'identité d'un attaquant.

## 2. Périmètre des preuves

L'énoncé précise que les heures de la table SQLite sont en UTC, tandis que le fichier `data_access.log` contient les heures locales de Paris. Les sources couvrent **963 événements** émis par **14 comptes distincts**. Le journal enregistre : heure, utilisateur, action, objet, nombre de lignes concernées et IP source. Il **ne contient ni le contenu des lignes exportées, ni la destination des fichiers, ni le résultat détaillé de l'authentification**.

Les adresses internes suivent le préfixe `10.20.x.x`. Les adresses `198.51.100.23` et `203.0.113.58` sont des **adresses fictives de documentation** présentes dans ce scénario pédagogique ; elles sont traitées comme **hors du réseau interne déclaré** et non comme la preuve d'une localisation géographique réelle.

L'annuaire décrit `svc_airflow` comme un **compte de service** : « Orchestrateur Airflow : extractions, intégration, data marts (batch de nuit) ». Il ne désigne **aucune personne physique** et ne contient **pas les permissions SQL effectives** du compte.

## 3. Activité chiffrée du compte `svc_airflow`

Sur l'ensemble du journal, **288 opérations** sont associées à `svc_airflow` :

| Action | Nombre d'opérations | Observation |
|---|---:|---|
| `SELECT` | **111** | 100 depuis l'IP interne, 11 depuis l'IP externe `198.51.100.23` |
| `INSERT` | **88** | Toutes depuis l'IP interne habituelle |
| `UPDATE` | **87** | Toutes depuis l'IP interne habituelle |
| `EXPORT` | **1** | 18 000 lignes de rémunération, IP `203.0.113.58` |
| `DELETE` | **1** | Journal d'accès ciblé, **0 ligne concernée** |
| **Total** | **288** | **275 internes + 13 externes** |

**Répartition des IP :**

| Adresse IP source | Nombre d'opérations | Types d'actions | Interprétation |
|---|---:|---|---|
| `10.20.11.148` | **275** | 100 SELECT, 88 INSERT, 87 UPDATE | IP interne habituelle du service |
| `198.51.100.23` | **11** | 11 SELECT | Lectures externes suspectes sur les sources, métadonnées, rôles et journal |
| `203.0.113.58` | **2** | 1 EXPORT, 1 DELETE | Export sensible puis commande visant le journal |
| **Total** | **288** | | |

Les **13 opérations hors réseau interne** sont toutes attribuées à `svc_airflow`. Il s'agit de **13 événements du journal**, pas de 13 transactions SQL au sens strict : aucune information de transaction ou de validation `COMMIT` n'est fournie.

### Focus : la table qui a été exportée

La table **`dw_rh.remuneration`** a été visée par les opérations suivantes du compte `svc_airflow` :

| Action sur `dw_rh.remuneration` | Nombre | IP |
|---|---:|---|
| `SELECT` | **25** | `10.20.11.148` uniquement |
| `INSERT` | **14** | `10.20.11.148` uniquement |
| `UPDATE` | **11** | `10.20.11.148` uniquement |
| `EXPORT` | **1** | `203.0.113.58` |

Ainsi, **25 requêtes SELECT** sur `dw_rh.remuneration` sont enregistrées **depuis l'IP interne** et **aucun SELECT depuis l'IP suspecte** sur cette table n'apparaît dans les journaux fournis. Cela **n'annule pas** le constat de l'EXPORT, qui est une opération distincte. La somme des lignes lues lors des 25 SELECT est **234 753** ; elle ne correspond pas à un nombre de salariés uniques ni à un volume transféré.

## 4. Chronologie détaillée des événements hors réseau interne

| Date et heure de Paris | IP | Action | Objet / lignes |
|---|---|---|---|
| **01/12 à 01 h 41** | `198.51.100.23` | SELECT | `raw_rh.sirh_salaries` — 3 lignes ; **premier événement suspect observé** |
| 01/12 à 01 h 43 | `198.51.100.23` | SELECT | `raw_rh.paie_extraction` — 2 lignes |
| 03/12 à 00 h 52 | `198.51.100.23` | SELECT | `information_schema.tables` — 121 lignes |
| 03/12 à 00 h 55 | `198.51.100.23` | SELECT | `information_schema.columns` — 66 lignes |
| 04/12 à 01 h 17 | `198.51.100.23` | SELECT | `pg_catalog.pg_roles` — 160 lignes |
| 04/12 à 01 h 19 | `198.51.100.23` | SELECT | `information_schema.table_privileges` — 138 lignes |
| 06/12 à 23 h 48 | `198.51.100.23` | SELECT | `pg_catalog.pg_user` — 95 lignes |
| 08/12 à 01 h 05 | `198.51.100.23` | SELECT | `information_schema.columns` — 21 lignes |
| 08/12 à 01 h 06 | `198.51.100.23` | SELECT | `information_schema.tables` — 51 lignes |
| 08/12 à 01 h 09 | `198.51.100.23` | SELECT | `pg_catalog.pg_roles` — 164 lignes |
| 08/12 à 01 h 11 | `198.51.100.23` | SELECT | `silver_data_access_log` — 50 lignes |
| **10/12 à 03 h 47** | `203.0.113.58` | **EXPORT** | **`dw_rh.remuneration` — 18 000 lignes** |
| **10/12 à 03 h 52** | `203.0.113.58` | **DELETE** | **`silver_data_access_log` — 0 ligne** |

**11 décembre, 08 h :** le RSSI reçoit l'alerte, selon l'énoncé. Le premier événement suspect **observé dans les journaux** date du 1er décembre ; cela ne prouve pas que le compte a été compromis à cette date précise ni qu'il n'y a pas eu d'activité plus ancienne.

## 5. Données touchées et impact potentiel

L'EXPORT porte sur **`dw_rh.remuneration`**, une table de données salariales individuelles dans le Data Warehouse. Ces données sont **confidentielles** et peuvent constituer des données personnelles lorsqu'elles sont reliées à un salarié. **18 000 lignes exportées ne signifient pas 18 000 salariés :** des historiques ou plusieurs enregistrements par salarié peuvent exister. Le nombre de personnes et les colonnes exactes doivent être vérifiés.

Deux premières consultations suspectes ont aussi visé `raw_rh.sirh_salaries` (3 lignes) et `raw_rh.paie_extraction` (2 lignes). Elles justifient d'étendre l'analyse au référentiel des salariés et à la paie. Les autres SELECT externes visent surtout les métadonnées et les informations sur les rôles ou permissions, ce qui peut évoquer une phase de reconnaissance ; cette intention reste une **hypothèse**.

**Autre EXPORT à distinguer :** le **30 novembre à 10 h 41**, `fin_1` exporte 48 lignes de `dm_masse_salariale.budget_ecarts` depuis l'IP interne `10.20.3.35`. Cet événement est distinct et ne suffit pas à lui seul à établir un incident ; son autorisation doit toutefois être vérifiée.

## 6. Écart avec la matrice des accès du projet

La politique du dossier préconise des **comptes ETL séparés**, le **moindre privilège** et un accès très restreint aux rémunérations individuelles. L'énoncé fournit un compte générique `svc_airflow` qui orchestre plusieurs étapes : c'est un **écart à analyser** entre le modèle cible documenté et le compte effectivement rencontré. L'EXPORT massif ne paraît pas nécessaire à sa mission normale de traitement nocturne ; il est donc **suspect**, sans qu'on puisse conclure automatiquement à une violation d'un droit SQL : **l'annuaire ne décrit pas les droits SQL réels**.

Il faut vérifier les commandes `GRANT`, les rôles hérités, les jobs Airflow exécutés, les secrets et la politique d'export. Il faut également réexaminer la séparation des comptes `svc_airflow` en comptes par étape si cette séparation est techniquement possible.

## 7. Réponse et décision à prendre

**Option A — Surveillance seule :** maintenir les droits et surveiller les prochains événements. Elle est **déconseillée** car une activité suspecte pourrait continuer.

**Option B — Confinement ciblé et collecte de preuves (recommandé) :** suspendre ou révoquer les identifiants de `svc_airflow` potentiellement compromis, bloquer les accès et exports suspects, préserver les journaux, évaluer l'impact sur les traitements légitimes et relancer uniquement depuis des identifiants assainis après vérification.

| Période depuis l'alerte | Actions recommandées |
|---|---|
| **0–15 minutes** | Réunir RSSI et équipe technique, contenir les accès suspects, conserver l'état des systèmes sans écraser les preuves. |
| **15–30 minutes** | Sauvegarder journaux d'accès, logs Airflow, authentification, proxy/réseau, historique des exports et permissions. |
| **30–60 minutes** | Déterminer les données et personnes potentiellement touchées, alerter DPO et direction, documenter la chronologie et les décisions. |

Pour la **CNIL**, le DPO doit déterminer s'il s'agit d'une violation de données personnelles et si elle présente un risque pour les droits et libertés. **Si un risque existe**, notification à la CNIL si possible dans les **72 heures après la prise de connaissance de la violation** ; si le risque est **élevé**, information des personnes concernées dans les meilleurs délais, sous réserve des exceptions prévues. La réception de l'alerte à 08 h le 11 décembre est un repère de chronologie, pas nécessairement la date juridique définitive de prise de connaissance de la violation. Toute décision doit être consignée.

## 8. Vérifications encore nécessaires

L'enquête a établi des **événements et des volumes enregistrés**, mais ne prouve pas l'identité du responsable, la destination de l'export, le téléchargement effectif du fichier par un tiers, l'étendue exacte des données ni l'effacement réussi des traces. Le `DELETE` de **0 ligne** ne démontre **aucune suppression effective**. Les données et journaux fournis ne permettent pas d'identifier une adresse de destination : `src` est une **adresse source**.

Pour lever ces incertitudes, il faut rechercher les logs d'authentification et réseau, les exécutions et historiques de jobs Airflow, les autorisations SQL effectives, l'emplacement des fichiers exportés, les sauvegardes et les logs indépendants. Les noms de tables et de comptes ont été introduits par l'énoncé ; ils ne sont pas tous définis par le dossier initial.

## 9. Réponses directes aux questions du professeur

**Quel utilisateur ?** `svc_airflow`, **compte de service**, identité humaine inconnue.  
**Combien d'opérations ?** **288**, dont 111 SELECT, 88 INSERT, 87 UPDATE, 1 EXPORT et 1 DELETE.  
**Combien depuis l'extérieur ?** **13 événements**, dont 11 SELECT, 1 EXPORT et 1 DELETE.  
**Quelles adresses IP ?** `10.20.11.148` (275 opérations internes), `198.51.100.23` (11 lectures hors réseau), `203.0.113.58` (1 export + 1 DELETE).  
**Combien de SELECT sur la table exportée ?** **25** sur `dw_rh.remuneration`, **tous depuis l'IP interne** ; **0 SELECT externe** sur cette table dans les traces fournies.  
**Quelle table a été exportée ?** `dw_rh.remuneration` ; **18 000 lignes** enregistrées le **10/12 à 03 h 47**.  
**Depuis quand ?** Premier événement suspect **observé** : **01/12 à 01 h 41**.  
**Les traces ont-elles été effacées ?** Pas établi : DELETE visant le journal, **0 ligne affectée**.  
**Faut-il notifier ?** À décider avec le DPO selon l'évaluation du risque ; pas de notification automatique sur la seule base d'une alerte.

**Auteur principal :** à préciser par le groupe conformément aux règles du cours (une seule signature au niveau du document, sans répétition en pied de page).
