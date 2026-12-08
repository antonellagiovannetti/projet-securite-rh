---
audience: equipe
maturity: brouillon
maturity_note: "À valider par le groupe après vérification de l'inventaire des données et des habilitations."
owner: "Walid Makboul"
ia: "ChatGPT utilisé pour structurer et rédiger la matrice des accès, proposer les rôles, les permissions et le schéma. Les choix restent à valider par le groupe."
---

# 04 — Rôles et matrice des accès aux données RH

**Projet :** Noria Logistique — Pipeline décisionnel RH sécurisé  
**Sujet :** n° 8 — Tableau de bord RH  
**Auteur principal :** Walid Makboul  
**Statut :** Brouillon à valider par le groupe

## 1. Objectif et périmètre

La gestion des accès constitue un élément essentiel de la sécurité du pipeline décisionnel RH de Noria Logistique.

Le pipeline centralise les données provenant du SIRH, du logiciel de paie, de la gestion des temps et absences (GTA) et de l'outil budgétaire. Ces informations sont intégrées dans PostgreSQL avant d'être mises à disposition des différents métiers à travers Power BI.

L'objectif est de garantir que chaque utilisateur accède uniquement aux données nécessaires à ses responsabilités professionnelles, tout en protégeant les informations personnelles et confidentielles des salariés.

Cette politique repose sur trois principes : le **moindre privilège**, la **séparation des responsabilités** et le **refus des accès par défaut**.

Les permissions définies concernent uniquement le pipeline décisionnel RH et non les applications opérationnelles d'origine.

## 2. Identification des rôles métiers

Les rôles sont définis selon les besoins d'utilisation des données et les responsabilités professionnelles de chaque utilisateur.

| Rôle | Données nécessaires | Finalité |
|---|---|---|
| Direction RH | Effectifs, contrats, absences et mouvements agrégés | Pilotage des ressources humaines |
| RH habilitées | Indicateurs RH et masse salariale agrégée | Analyse sociale et salariale |
| Responsable paie | Rémunérations et primes agrégées | Contrôle des indicateurs de paie |
| Direction financière | Masse salariale, budget et écarts | Pilotage financier |
| Direction générale | Indicateurs RH et financiers consolidés | Pilotage stratégique |
| Manager | Effectifs et absentéisme agrégés de son site | Organisation des équipes |

### 2.1 Direction RH

La direction RH consulte les indicateurs permettant d'analyser l'évolution des effectifs, des contrats et de l'absentéisme.

Elle utilise principalement le Data Mart `dm_pilotage_rh`. Les informations sont présentées sous forme d'indicateurs collectifs et non de dossiers individuels.

### 2.2 Responsable paie et direction financière

Ces utilisateurs disposent d'un accès au Data Mart `dm_masse_salariale`.

Le responsable paie peut contrôler la cohérence des montants agrégés provenant du logiciel de paie, tandis que la direction financière analyse les dépenses salariales et les écarts entre le budget prévisionnel et les dépenses réelles.

Les salaires individuels restent exclus des tableaux de bord. Leur traitement opérationnel relève du logiciel de paie et de ses propres habilitations.

### 2.3 Direction générale

La direction générale consulte une synthèse consolidée des effectifs, de l'absentéisme et des dépenses de personnel.

Son accès repose sur des vues agrégées provenant des Data Marts RH et financiers. Elle ne dispose pas d'un accès direct aux données individuelles du Data Warehouse.

### 2.4 Managers

Les managers consultent uniquement les indicateurs collectifs correspondant à leur périmètre de responsabilité.

Par exemple, un manager de Lille peut suivre les effectifs et l'absentéisme de Lille, mais ne peut pas consulter les indicateurs réservés aux managers de Lyon ou de Nantes.

Cette restriction est appliquée au niveau des données et pas uniquement dans l'interface Power BI.

## 3. Matrice des accès métiers

La matrice suivante présente les autorisations proposées pour les principaux ensembles de données du pipeline.

**Légende :** A = données agrégées ; C = données consolidées ; S = données agrégées limitées au site ; X = accès interdit.

| Données | RH | RH habilitées | Paie | Finance | Direction générale | Manager |
|---|---|---|---|---|---|---|
| Effectifs et mouvements | A | A | X | X | C | S |
| Statistiques sur les contrats | A | A | X | X | X | X |
| Absentéisme | A | A | X | X | C | S |
| Salaires individuels | X | X | X | X | X | X |
| Masse salariale | X | A | A | A | C | X |
| Budget salarial | X | X | X | A | C | X |
| Informations médicales | X | X | X | X | X | X |

Les autorisations sont appliquées à travers les vues métiers et les tableaux de bord Power BI.

Aucun utilisateur métier ne dispose d'un accès direct aux tables `raw_rh` ou `dw_rh`.

Les données individuelles nécessaires aux calculs restent protégées dans les zones techniques du pipeline. Les tableaux de bord exposent uniquement les résultats autorisés.

## 4. Matrice des rôles techniques

Les traitements automatisés utilisent des comptes de service distincts afin de limiter les permissions à chaque étape du pipeline.

| Ressource | ETL Ingestion | ETL Intégration | ETL Reporting | Data Engineer | Administrateur BDD |
|---|---|---|---|---|---|
| `raw_rh` | Écriture | Lecture | X | Accès exceptionnel | Administration contrôlée |
| `dw_rh` | X | Lecture / écriture | Lecture | Accès technique limité | Administration contrôlée |
| `dm_pilotage_rh` | X | X | Écriture | Accès technique limité | Administration contrôlée |
| `dm_masse_salariale` | X | X | Écriture | Accès technique limité | Administration contrôlée |
| `dm_management` | X | X | Écriture | Accès technique limité | Administration contrôlée |
| Journaux techniques | Limités à son activité | Limités à son activité | Limités à son activité | Lecture autorisée | Administration contrôlée |

### 4.1 Comptes ETL

Les comptes ETL sont utilisés uniquement pour les traitements automatisés.

Le compte **ETL Ingestion** récupère les informations provenant des différentes sources et les charge dans la zone Raw.

Le compte **ETL Intégration** lit les données Raw, réalise les transformations nécessaires et alimente le Data Warehouse.

Le compte **ETL Reporting** consulte les données nécessaires du Data Warehouse et alimente les trois Data Marts.

Cette séparation évite qu'un seul compte technique dispose de toutes les permissions sur le pipeline.

### 4.2 Data Engineer et administrateur

Le Data Engineer assure la maintenance et le contrôle de qualité des traitements. Ses accès ordinaires sont limités aux informations techniques, aux métadonnées et aux journaux autorisés.

Tout accès exceptionnel aux données personnelles doit être justifié, approuvé, temporaire et journalisé.

L'administrateur PostgreSQL gère l'infrastructure, les sauvegardes et les permissions. Ses privilèges techniques élevés doivent être contrôlés et tracés.

Le RSSI supervise les habilitations sensibles et les incidents de sécurité. Le DPO intervient dans la validation des règles concernant les données personnelles.

## 5. Schéma de contrôle des accès

Le schéma horizontal suivant présente le parcours des données, les comptes techniques et les rôles métiers autorisés à consulter les indicateurs.

```mermaid
flowchart LR
    A["Sources RH<br/>SIRH, Paie, GTA, ERP"]
    B["ETL<br/>Ingestion"]
    C["Raw RH"]
    D["ETL<br/>Intégration"]
    E["Data Warehouse RH"]
    F["ETL<br/>Reporting"]

    G["dm_pilotage_rh"]
    H["dm_masse_salariale"]
    I["dm_management"]

    J["Direction RH"]
    K["RH habilitées<br/>Paie / Finance"]
    L["Direction générale"]
    M["Managers<br/>de leur site"]

    A --> B --> C --> D --> E --> F

    F --> G
    F --> H
    F --> I

    G --> J
    G --> L

    H --> K
    H --> L

    I --> M
```

Les flèches représentent les flux de données et les possibilités de consultation autorisées, et non des permissions SQL directes.

Les utilisateurs métiers accèdent aux indicateurs à travers Power BI. La direction générale consulte uniquement les vues consolidées autorisées.

## 6. Restrictions de sécurité

### 6.1 Contrôle des accès par rôle

La gestion des accès repose sur un modèle RBAC (*Role-Based Access Control*), permettant d'attribuer les permissions selon les responsabilités professionnelles de chaque utilisateur. Ainsi, les ressources accessibles à la direction RH, aux responsables financiers et aux managers sont différentes. Chaque utilisateur dispose uniquement des droits nécessaires à ses missions, et tout changement de poste entraîne une réévaluation de ses autorisations afin de préserver la confidentialité des données RH.

### 6.2 Filtrage des données par site

Les managers doivent accéder uniquement aux indicateurs correspondant à leur site d'affectation.

Le filtrage s'appuie sur le site associé à leur identité professionnelle.

| Utilisateur | Lyon | Lille | Nantes |
|---|---|---|---|
| Manager Lyon | Autorisé | Interdit | Interdit |
| Manager Lille | Interdit | Autorisé | Interdit |
| Manager Nantes | Interdit | Interdit | Autorisé |

La restriction pourra être appliquée par des vues PostgreSQL adaptées et par la sécurité au niveau des lignes dans Power BI.

Si Power BI utilise un mode d'importation, les contrôles RLS doivent être correctement appliqués dans le modèle Power BI.

### 6.3 Protection des données sensibles

Les salaires individuels, les identifiants techniques des salariés et les informations médicales ne doivent pas apparaître dans les tableaux de bord.

Les données sont agrégées avant leur exposition aux utilisateurs métiers.

Un seuil minimal de 10 salariés est proposé pour la diffusion des indicateurs sensibles. Ce seuil reste à valider et doit être complété par des contrôles contre la réidentification par filtrage ou recoupement.

### 6.4 Contrôle des exports

Les exports de données depuis Power BI sont interdits par défaut.

Une exception peut être accordée lorsqu'un besoin professionnel est justifié, après validation du responsable métier.

Les exports autorisés doivent être limités aux informations nécessaires et faire l'objet d'une traçabilité adaptée.

## 7. Attribution et révocation des accès

Les habilitations suivent le cycle de vie professionnel des utilisateurs.

Lors de l'arrivée d'un salarié, son responsable demande les permissions nécessaires. Le responsable métier valide la demande avant son application par l'administrateur habilité.

Lors d'un changement de poste ou de site, les anciens droits sont supprimés et remplacés par les nouveaux.

En cas de départ, les accès sont révoqués au moment où ils ne sont plus nécessaires.

Les accès exceptionnels doivent être limités dans le temps et supprimés automatiquement ou contrôlés à leur expiration.

## 8. Règle de revue des habilitations

Une revue trimestrielle des accès est proposée pour vérifier que les permissions correspondent toujours aux responsabilités des utilisateurs.

Cette revue porte sur les comptes actifs, les rôles attribués, les restrictions par site et les accès exceptionnels.

La direction RH valide les besoins métier concernant les données RH. La direction financière valide les besoins liés aux indicateurs budgétaires.

Le RSSI contrôle les habilitations sensibles et l'administrateur applique les corrections nécessaires.

Chaque revue doit conserver une trace des décisions, notamment les accès maintenus, modifiés ou supprimés.

Une vérification supplémentaire intervient après un changement organisationnel important ou un incident de sécurité.

La fréquence trimestrielle reste à confirmer par le groupe.

## 9. Journalisation et traçabilité

La journalisation permet de détecter les accès suspects et de faciliter les investigations en cas d'incident.

Les événements à tracer comprennent les connexions, les modifications de permissions, les accès privilégiés, les tentatives d'accès non autorisées détectables et les exports sensibles.

Les comptes techniques ETL font également l'objet d'une surveillance afin de repérer les comportements inhabituels.

Les journaux doivent être protégés contre les modifications non autorisées et accessibles uniquement aux personnes habilitées.

Ils ne doivent pas contenir inutilement les salaires, les informations médicales ou le contenu complet des données RH.

---

**Auteur principal : Walid Makboul**

*Document de travail — décisions soumises à validation du groupe.*
