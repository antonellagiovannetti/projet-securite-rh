---
audience: equipe
maturity: brouillon
maturity_note: "À valider avec le groupe après vérification de l'inventaire des données."
owner: Walid Makboul
ia: "ChatGPT utilisé pour structurer et rédiger la matrice des accès. Les choix sont à valider par le groupe."
---

# 04 — Matrice des accès

**Projet :** Noria Logistique — Pipeline décisionnel RH  
**Auteur :** Walid Makboul

## 1. Objectif

Définir les droits d'accès aux données du pipeline RH selon les responsabilités des utilisateurs.

Principes retenus :
- Accès interdit par défaut.
- Moindre privilège.
- Séparation des rôles métiers et techniques.
- Restriction des données selon le site.
- Traçabilité des accès sensibles.

## 2. Rôles d'accès

| Rôle | Responsabilité |
|---|---|
| Direction RH | Suivi des effectifs et des absences |
| RH habilitées | Suivi de la masse salariale agrégée |
| Direction financière | Suivi du budget et de la masse salariale |
| Direction générale | Consultation des indicateurs consolidés |
| Manager | Consultation des indicateurs de son site |
| Data Engineer | Maintenance technique du pipeline |
| Administrateur PostgreSQL | Administration de la base de données |
| ETL Ingestion | Chargement des données dans Raw |
| ETL Intégration | Alimentation du Data Warehouse |
| ETL Reporting | Alimentation des Data Marts |
| RSSI | Contrôle de sécurité |
| DPO | Contrôle de conformité RGPD |

## 3. Matrice des accès métiers

**Légende :**
- A : lecture des données agrégées.
- S : lecture limitée au site autorisé.
- T : accès aux informations techniques uniquement.
- X : accès interdit.

| Ressource | RH | RH habilitées | Finance | Direction | Manager | Data Engineer |
|---|---|---|---|---|---|---|
| Raw RH | X | X | X | X | X | X |
| Data Warehouse individuel | X | X | X | X | X | X |
| Data Mart RH | A | A | X | A consolidé | X | T |
| Data Mart Masse salariale | X | A | A | A consolidé | X | T |
| Data Mart Management | X | X | X | X | S | T |
| Salaires individuels | X | X | X | X | X | X |
| Informations médicales | X | X | X | X | X | X |

Les utilisateurs métiers consultent les indicateurs via Power BI, sans accès direct aux tables PostgreSQL.

## 4. Accès techniques

| Ressource | ETL Ingestion | ETL Intégration | ETL Reporting |
|---|---|---|---|
| Raw RH | INSERT | SELECT | X |
| Data Warehouse | X | SELECT, INSERT, UPDATE | SELECT |
| Data Marts | X | X | SELECT, INSERT, UPDATE |

Les permissions sont limitées aux tables nécessaires à chaque traitement.

Les comptes techniques sont distincts des comptes utilisateurs.

## 5. Restrictions de sécurité

- Les managers accèdent uniquement aux indicateurs de leur site : Lyon, Lille ou Nantes.
- Les données individuelles ne sont pas exposées dans Power BI.
- Les salaires individuels et les informations médicales sont exclus des tableaux de bord.
- Les exports sont interdits par défaut.
- Un seuil de 10 salariés est proposé pour masquer les indicateurs sensibles des petits groupes.
- Les accès exceptionnels doivent être justifiés, autorisés et journalisés.

Le seuil de 10 salariés reste à valider avec le groupe.

## 6. Gestion des habilitations

| Situation | Mesure |
|---|---|
| Arrivée d'un salarié | Attribution des droits nécessaires |
| Changement de poste | Modification des permissions |
| Changement de site | Mise à jour du périmètre autorisé |
| Départ | Suppression des accès |
| Incident de sécurité | Suspension du compte concerné |

Les demandes d'accès sont validées par le responsable métier avant application par l'administrateur habilité.

## 7. Revue des accès

Une vérification des habilitations est proposée tous les trois mois.

Elle comprend :
- La vérification des comptes actifs.
- Le contrôle des rôles attribués.
- La suppression des permissions inutiles.
- Le contrôle des accès temporaires.
- La conservation d'une trace des décisions.

La Direction RH valide les besoins métier et le RSSI supervise les contrôles de sécurité.

## 8. Journalisation

Les événements suivants doivent être tracés :

- Connexions réussies et échouées.
- Modifications des permissions.
- Accès privilégiés.
- Tentatives d'accès non autorisées détectables.
- Exports exceptionnels.
- Activités des comptes techniques.

Les journaux ne doivent pas contenir de données RH sensibles inutiles.

## 9. Justification des choix

| Décision | Justification |
|---|---|
| RBAC | Adapter les permissions aux responsabilités |
| Filtrage par site | Empêcher les accès entre entrepôts |
| Séparation des comptes ETL | Limiter les conséquences d'une compromission |
| Interdiction des exports | Réduire les risques de divulgation |
| Revue trimestrielle | Identifier les permissions devenues inutiles |
| Journalisation | Faciliter la détection et l'analyse des incidents |

## 10. Points à valider

- Seuil minimal de diffusion des indicateurs.
- Fréquence définitive des revues d'accès.
- Configuration des restrictions dans Power BI.
- Correspondance entre les rôles et les tables définitives.
- Procédure d'accès exceptionnel.

**Auteur principal : Walid Makboul**
