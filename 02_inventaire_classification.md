---
audience: equipe
maturity: brouillon
maturity_note: "À valider par le groupe, notamment les granularités, classifications et règles de confidentialité."
owner: "Antonella Giovannetti"
ia: "ChatGPT utilisé pour structurer et rédiger le document à partir de la fiche projet et du premier inventaire."
---

# Fiche 02 — Inventaire et classification des données

## 1. Objectifs du document

Noria Logistique, entreprise fictive de 500 salariés répartis entre Lyon, Lille et Nantes, souhaite centraliser ses données RH afin de produire des indicateurs décisionnels sécurisés. Aucune donnée réelle ne sera utilisée dans le projet pédagogique.

Cette fiche vise à recenser les sources, identifier et justifier les données nécessaires, qualifier leur nature au regard du RGPD, attribuer une classification, définir les protections associées et préparer les livrables de sécurité et de conformité.

## 2. Inventaire et classification

L'inventaire identifie les données, leur provenance, leur emplacement, leur utilité et leurs destinataires. La classification évalue les conséquences de leur divulgation et détermine leur niveau de protection.

```mermaid
flowchart TD
 A[Identifier les données] --> B[Justifier leur utilisation]
 B --> C[Évaluer les risques]
 C --> D[Attribuer une classification]
 D --> E[Définir les protections]
```

Cette démarche applique la minimisation dès la conception, avant la collecte.

## 3. Besoins métiers

| Domaine | Indicateurs | Destinataires |
|---|---|---|
| Effectifs | Effectif actif, répartition par site et service | RH, managers, direction |
| Mouvements | Entrées, sorties, turnover | RH, direction |
| Contrats | Répartition CDI, CDD et autres contrats | RH |
| Absentéisme | Jours d'absence, taux, évolution mensuelle | RH, managers, direction |
| Masse salariale | Masse salariale brute, primes | RH habilitées, finance, direction |
| Budget | Prévisionnel, réalisé, écarts | Finance, direction |

Les managers ne consultent que les indicateurs collectifs de leur site. Les permissions exactes seront définies dans la matrice des habilitations. Les évaluations et formations restent hors périmètre conformément à la fiche projet.

## 4. Inventaire des systèmes sources

| Référence | Source | Responsable métier | Fréquence proposée | Extraction envisagée |
|---|---|---|---|---|
| SRC-01 | SIRH SaaS | Direction RH | Quotidienne | API REST |
| SRC-02 | Logiciel de paie | Responsable paie | Mensuelle | API ou fichier sécurisé |
| SRC-03 | GTA | Responsable gestion des temps | Quotidienne | API REST |
| SRC-04 | ERP budgétaire | Direction financière | Mensuelle | API ou fichier sécurisé |

| Source | Données recherchées | Finalité |
|---|---|---|
| SIRH | Identifiant technique, contrat, site, service, dates d'entrée et sortie | Effectifs et mouvements |
| Paie | Identifiant technique, période, rémunération brute, primes | Masse salariale |
| GTA | Identifiant technique, période, jours théoriques et jours d'absence | Absentéisme |
| ERP | Site, service, période, budget prévisionnel | Comparaison au budget |

Les modalités d'extraction sont des hypothèses, les applications étant fictives.

## 5. Référentiel de classification

| Niveau | Définition | Exemples |
|---|---|---|
| C1 — Interne | Impact faible en cas de divulgation | Référentiel des sites et services |
| C2 — Confidentiel | Impact significatif sur la vie privée ou l'entreprise | Identifiant salarié, contrat, budget agrégé |
| C3 — Restreint | Impact financier, professionnel ou social important | Salaire, primes, historique individuel d'absence |
| C4 — Très restreint | Risque grave pour les personnes | Diagnostic médical, certificat médical, NIR |

La classification dépend de la nature des données, des conséquences d'une divulgation et des possibilités de recoupement. Un site seul est C1, mais associé à un salarié, il participe à un ensemble C2.

### 5.1. Protections associées

| Mesure | C1 | C2 | C3 | C4 |
|---|---|---|---|---|
| Authentification | Oui | Oui | Oui | Renforcée |
| Contrôle d'accès RBAC | Oui | Oui | Renforcé | Renforcé |
| Chiffrement en transit et au repos | Oui | Oui | Oui | Renforcé |
| Pseudonymisation | Non nécessaire | Selon usage | Si applicable | Si applicable |
| Journalisation des accès sensibles | Selon besoin | Oui | Oui | Renforcée |
| Restriction des exports | Selon besoin | Oui | Forte | Très forte |
| Habilitation spécifique | Selon usage | Oui | Oui | Oui |
| Présence dans le pipeline | Autorisée | Autorisée | Contrôlée | Exclue |

Ces mesures sont des exigences proposées, non des protections déjà déployées.

## 6. Qualification RGPD

La classification interne ne doit pas être confondue avec les catégories particulières de données de l'article 9 du RGPD. Un salaire individuel est confidentiel mais ne relève pas, en lui-même, de cet article.

| Donnée | Personnelle | Article 9 | Classe |
|---|---|---|---|
| Nom d'entrepôt seul | Non | Non | C1 |
| Identifiant salarié | Oui | Non | C2 |
| Contrat associé au salarié | Oui | Non | C2 |
| Salaire et prime individuels | Oui | Non | C3 |
| Durée individuelle d'absence | Oui | Selon contexte | C3 sous réserve |
| Diagnostic médical | Oui | Oui | C4 |
| NIR | Oui | Non, régime spécifique | C4 |
| Budget agrégé | Non en principe | Non | C2 |

### 6.1. Principes applicables

| Principe | Application |
|---|---|
| Limitation des finalités | Pilotage RH défini |
| Minimisation | Extraction des seuls champs nécessaires |
| Exactitude | Contrôles de qualité et corrections |
| Limitation de conservation | Durées justifiées et purge |
| Intégrité et confidentialité | Chiffrement, habilitations, audit |
| Responsabilité | Documentation des décisions |

### 6.2. Pseudonymisation et anonymisation

Exemple fictif : le matricule EMP001 est remplacé par P8X42K dans le DW, tandis que le site et le salaire restent disponibles pour les calculs. La correspondance doit être protégée séparément. Une donnée pseudonymisée demeure personnelle. Un agrégat n'est pas automatiquement anonyme.

La base légale, les droits des personnes, le registre des traitements, les durées et la nécessité d'une AIPD seront étudiés dans le livrable RGPD dédié.

## 7. Dictionnaire des données collectées

Les noms techniques, types SQL et granularités sont des propositions de conception.

### 7.1. `employees` — SIRH

Grain : un salarié dans le référentiel courant. Classe maximale C2.

| Champ | Type SQL | Finalité | Personnel | Classe |
|---|---|---|---|---|
| employee_id | VARCHAR | Rapprochement | Oui | C2 |
| site_id | VARCHAR | Affectation site | Oui | C2 |
| department_id | VARCHAR | Affectation service | Oui | C2 |
| contract_type | VARCHAR | Répartition des contrats | Oui | C2 |
| hire_date | DATE | Entrées | Oui | C2 |
| termination_date | DATE | Sorties | Oui | C2 |

Les changements d'affectation et de contrat devront être historisés dans le DW.

### 7.2. `sites_departments` — SIRH

Grain : un service rattaché à un site. Classe maximale C1 isolément.

| Champ | Type SQL | Finalité | Personnel | Classe |
|---|---|---|---|---|
| site_id | VARCHAR | Identifier le site | Non | C1 |
| site_name | VARCHAR | Libellé du site | Non | C1 |
| department_id | VARCHAR | Identifier le service | Non | C1 |
| department_name | VARCHAR | Libellé du service | Non | C1 |

### 7.3. `work_schedule` — GTA

Grain : un salarié par mois. Classe maximale C2.

| Champ | Type SQL | Finalité | Personnel | Classe |
|---|---|---|---|---|
| employee_id | VARCHAR | Rapprochement | Oui | C2 |
| reference_month | DATE | Période | Oui | C2 |
| scheduled_days | NUMERIC | Jours théoriques | Oui | C2 |

### 7.4. `absences` — GTA

Grain : un salarié par mois. Classe maximale C3 sous réserve de ne pas révéler de données de santé.

| Champ | Type SQL | Finalité | Personnel | Classe |
|---|---|---|---|---|
| employee_id | VARCHAR | Rapprochement | Oui | C2 |
| reference_month | DATE | Période | Oui | C2 |
| absent_days | NUMERIC | Jours d'absence retenus | Oui | C3 |

**Taux d'absentéisme = somme des jours d'absence / somme des jours théoriques × 100.** Le périmètre des absences et le traitement des dénominateurs nuls devront être validés. Aucun motif médical ni justificatif n'est transmis.

### 7.5. `payroll` — Paie

Grain : un salarié par mois de paie. Classe maximale C3.

| Champ | Type SQL | Finalité | Personnel | Classe |
|---|---|---|---|---|
| employee_id | VARCHAR | Rapprochement | Oui | C2 |
| payroll_month | DATE | Période | Oui | C2 |
| base_salary | NUMERIC | Analyse du salaire de base | Oui | C3 |
| bonus_amount | NUMERIC | Analyse des primes | Oui | C3 |
| gross_salary_total | NUMERIC | Masse salariale brute | Oui | C3 |

Les primes déjà incluses dans le brut total ne doivent pas être additionnées une seconde fois.

### 7.6. `payroll_budget` — ERP budgétaire

Grain proposé : un site, un service et un mois. Classe maximale C2.

| Champ | Type SQL | Finalité | Personnel | Classe |
|---|---|---|---|---|
| site_id | VARCHAR | Analyse par site | Non | C1 |
| department_id | VARCHAR | Analyse par service | Non | C1 |
| budget_month | DATE | Période | Non | C1 |
| budget_amount | NUMERIC | Budget de masse salariale | Non sous réserve | C2 |

La granularité ne doit pas permettre de déduire une rémunération individuelle.

## 8. Modèle relationnel logique

```mermaid
erDiagram
 SITES_DEPARTMENTS ||--o{ EMPLOYEES : affectation
 SITES_DEPARTMENTS ||--o{ PAYROLL_BUDGET : budget
 EMPLOYEES ||--o{ WORK_SCHEDULE : planning
 EMPLOYEES ||--o{ ABSENCES : absences
 EMPLOYEES ||--o{ PAYROLL : paie
 SITES_DEPARTMENTS {
  string site_id PK
  string department_id PK
  string site_name
  string department_name
 }
 EMPLOYEES {
  string employee_id PK
  string site_id FK
  string department_id FK
  string contract_type
  date hire_date
  date termination_date
 }
 WORK_SCHEDULE {
  string employee_id PK, FK
  date reference_month PK
  numeric scheduled_days
 }
 ABSENCES {
  string employee_id PK, FK
  date reference_month PK
  numeric absent_days
 }
 PAYROLL {
  string employee_id PK, FK
  date payroll_month PK
  numeric base_salary
  numeric bonus_amount
  numeric gross_salary_total
 }
 PAYROLL_BUDGET {
  string site_id PK, FK
  string department_id PK, FK
  date budget_month PK
  numeric budget_amount
 }
```

Modèle simplifié : le couple site_id et department_id constitue la clé organisationnelle. L'historisation du DW et les éventuelles affectations multiples restent à modéliser.

## 9. Données volontairement exclues

| Donnée | Classe | Justification |
|---|---|---|
| Nom et prénom | C2 | Identifiant technique suffisant |
| Adresse et téléphone privés | C2 | Inutiles aux indicateurs |
| Date de naissance | C2 | Aucun indicateur d'âge |
| Situation familiale | C2 | Hors périmètre |
| NIR | C4 | Identifiant à risque élevé |
| RIB et IBAN | C3 | Utiles au paiement uniquement |
| Bulletin de paie complet | C3 à C4 | Montants sélectionnés suffisants |
| Taux de prélèvement personnel | C3 | Inutile au reporting |
| Diagnostic et certificat médical | C4 | Données de santé non nécessaires |
| Motif médical d'absence | C4 | Risque de révéler la santé |
| Évaluation individuelle | C3 | Hors périmètre |
| Commentaires libres | C3 à C4 | Collecte excessive |
| Productivité individuelle | C3 | Hors finalité |

L'exclusion intervient avant le stockage Raw.

## 10. Classification dans le pipeline

```mermaid
flowchart TD
 A[SIRH / Paie / GTA / ERP] --> B[Ingestion sécurisée et minimisation]
 B --> C[raw_rh : C1 à C3]
 C --> D[ETL / ELT intégration]
 D --> E[dw_rh : C1 à C3]
 E --> F[ETL / ELT métier et contrôles]
 F --> G[dm_pilotage_rh]
 F --> H[dm_masse_salariale]
 F --> I[dm_management]
 G --> J[Power BI RH]
 H --> K[Power BI Finance]
 I --> L[Power BI Managers]
 G --> M[Power BI Direction]
 H --> M
```

| Couche | Nature | Classe maximale cible | Risque principal |
|---|---|---|---|
| Sources | Dossiers complets | C4 | Collecte excessive |
| Ingestion | Données sélectionnées | C3 | Interception |
| Raw | Extraits individuels minimisés | C3 | Accès non autorisé |
| DW | Données intégrées, historiques et pseudonymisées | C3 | Recoupement |
| Data Marts | Agrégats | C2 sous réserve | Réidentification |
| Power BI | Restitutions métiers | C2 sous réserve | Partage et export |
| Sauvegardes | Copies des données | C3 | Fuite |

Toute diminution de classification doit être justifiée par une évaluation du risque résiduel. Les données révélant la santé doivent être exclues ou faire l'objet d'une révision du périmètre avant ingestion.

## 11. Inventaire des données produites

| Data Mart | Jeu de données proposé | Contenu | Granularité | Classe cible |
|---|---|---|---|---|
| dm_pilotage_rh | fact_effectifs | Effectif actif | Mois, site, service | C2 |
| dm_pilotage_rh | fact_mouvements | Entrées, sorties, turnover | Mois, site | C2 |
| dm_pilotage_rh | fact_contrats | Nombre par contrat | Mois, site, contrat | C2 |
| dm_pilotage_rh | fact_absenteisme | Jours d'absence et taux | Mois, site, service | C2 |
| dm_masse_salariale | fact_masse_salariale | Masse salariale brute | Mois, site, service | C2 |
| dm_masse_salariale | fact_primes | Total des primes | Mois, site | C2 |
| dm_masse_salariale | fact_budget | Budget prévisionnel | Mois, site, service | C2 |
| dm_masse_salariale | fact_ecart_budgetaire | Réalisé, budget, écart | Mois, site, service | C2 |
| dm_management | fact_effectifs_site | Effectifs disponibles | Mois, site | C2 |
| dm_management | fact_absences_site | Jours d'absence et taux | Mois, site | C2 |

| Dashboard | Destinataire | Périmètre |
|---|---|---|
| RH | Direction RH | Tous sites |
| Finance | Finance et RH habilitées | Agrégats financiers |
| Managers | Responsables d'entrepôt | Site autorisé uniquement |
| Exécutif | Direction générale | Synthèse consolidée des DM RH et Finance |

### 11.1. Divulgation indirecte

Exemple : deux salariés ont un salaire moyen de 3 000 euros. Si le salaire du premier est connu (2 500 euros), celui du second se déduit : 2 × 3 000 − 2 500 = 3 500 euros.

Un seuil minimal de diffusion, des restrictions de filtres et d'exports et des tests de recoupement devront être définis dans l'étude des risques. Les classes C2 des agrégats sont conditionnées à ces contrôles.

## 12. Métadonnées et journaux

### 12.1. Ingestion et traitement

| Champ | Utilité | Classe |
|---|---|---|
| batch_id | Identifier un chargement | C1 |
| source_system | Identifier la source | C1 |
| ingestion_timestamp | Horodater la réception | C1 |
| processing_status | Résultat du traitement | C1 |
| rows_received | Volume reçu | C1 à C2 |
| rows_rejected | Volume rejeté | C1 à C2 |
| error_code | Identifier une erreur | C1 |
| execution_duration | Durée du traitement | C1 |

### 12.2. Accès et sécurité

| Champ | Utilité | Classe |
|---|---|---|
| actor_id | Identifier le compte | C2 |
| access_timestamp | Horodater l'accès | C2 |
| resource_name | Ressource consultée | C2 |
| action | Opération réalisée | C2 |
| access_status | Accès accepté ou refusé | C2 |
| rows_affected | Volume concerné | C2 |
| export_id | Identifier un export | C2 |
| source_ip | Origine technique | C2 |

Les journaux ne doivent contenir ni rémunérations, ni données médicales, ni secrets, ni contenu brut des enregistrements. Ils servent notamment à l'investigation des incidents.

## 13. Conservation et cycle de vie

| Emplacement | Principe | Suppression |
|---|---|---|
| Sources | Obligations et finalités propres | Politique source |
| Fichiers temporaires | Temps nécessaire au transfert | Après traitement |
| Raw | Contrôle et rejeu temporaires | Purge automatisée |
| DW | Historique nécessaire | Purge ou anonymisation |
| Data Marts | Besoins de restitution | Suppression des périodes expirées |
| Power BI | Besoins de consultation | Suppression des jeux obsolètes |
| Journaux | Besoins de sécurité proportionnés | Rotation et purge |
| Sauvegardes | Politique de reprise | Expiration |

Les durées exactes et la localisation effective des copies restent à documenter avec les responsables métiers et le DPO.

## 14. Responsabilités et maintien

| Acteur | Responsabilité |
|---|---|
| Direction RH | Valider finalités et données RH |
| Direction financière | Valider rémunérations et budget |
| Équipe Data | Maintenir dictionnaire et cartographie |
| Administrateur PostgreSQL | Documenter stockage et protections |
| RSSI | Valider classifications et exigences |
| DPO | Conseiller sur la conformité RGPD |

L'inventaire doit être actualisé lors d'un ajout de source, de champ ou d'indicateur, d'un changement d'hébergement ou de finalité.

## 15. Synthèse et validation

| Indicateur | Nombre |
|---|---:|
| Systèmes sources | 4 |
| Tables sources logiques | 6 |
| Champs métiers inventoriés | 25 |
| Data Marts | 3 |
| Champs C1 | 7 |
| Champs C2 | 14 |
| Champs C3 | 4 |
| Champs C4 | 0 |

Ces décomptes portent sur les champs du dictionnaire, hors journaux et métadonnées. L'inventaire constitue le socle des futurs travaux de sécurisation, de gouvernance et de conformité.
