---
audience: equipe
maturity: brouillon
maturity_note: "À revalider après validation des exigences par le RSSI, le DPO et la DRH, et confirmation du budget par le FinOps."
owner: "Ala eddine Yakoubi"
ia: "ChatGPT Aide à la structuration, à la rédaction et à la reformulation à partir du cadrage du projet."
---

# 9. Définition des exigences de sécurité

## 9.1. Objectif

Le pipeline RH de Noria Logistique traite les données personnelles de 500 salariés afin de produire des indicateurs sur les salaires, l'absentéisme, les évaluations annuelles et les formations. Ces informations doivent être protégées depuis leur collecte jusqu'à leur consultation dans Power BI.

Les exigences de sécurité répondent aux risques identifiés dans la partie 8. Elles visent à garantir la confidentialité, l'intégrité, la disponibilité et la traçabilité des données. Noria retient une approche de **défense en profondeur**, en combinant plusieurs protections complémentaires, adaptées à la taille de l'entreprise, aux moyens de l'équipe informatique et à la sensibilité des données RH.

## 9.2. Exigences de sécurité retenues

### 9.2.1. Protection des accès et de l'infrastructure

#### SEC-01 — Contrôle des accès et Zero Trust

Le principe Zero Trust consiste à ne faire confiance à aucun accès par défaut. Chez Noria, la DRH, les managers et les équipes techniques disposent uniquement des droits prévus dans la matrice RBAC. Par exemple, un manager ne doit pas pouvoir consulter les salaires individuels ni les données brutes des salariés. Le MFA protège les comptes humains, y compris pour les accès internes. Les droits sont révisés tous les trois mois et retirés dès qu'ils ne sont plus nécessaires.

#### SEC-02 — Isolation du réseau

L'isolation réseau permet de séparer les ressources sensibles du reste du système informatique. Noria place Airflow et les ressources de stockage RH dans un réseau privé OVHcloud vRack, sans exposition directe des services internes à Internet. Les accès entre Bronze, Silver et Gold sont limités aux traitements autorisés. Ainsi, une intrusion dans un autre service de l'entreprise ne doit pas donner directement accès aux données RH.

#### SEC-03 — Pare-feu

Un pare-feu filtre les connexions réseau. Noria utilise les Security Groups d'OVHcloud sur les interfaces compatibles et nftables sur les serveurs Linux lorsque cela est nécessaire. Seuls les flux utiles entre les sources RH, Airflow, le stockage et les services de restitution sont autorisés. Une connexion non prévue vers le serveur Airflow doit être bloquée, ce qui réduit les risques d'accès aux données des salariés.

#### SEC-04 — Détection des intrusions (IDS)

Un IDS détecte les activités réseau suspectes et génère des alertes. Noria déploie Suricata sur un point du réseau où les flux à surveiller sont visibles. Si des tentatives de connexion inhabituelles visent les services RH, une alerte est transmise à Wazuh et peut être analysée par le RSSI. Le mode IDS est retenu pour éviter un blocage automatique susceptible de perturber les traitements RH.

#### SEC-05 — Gestion des vulnérabilités et protection contre les Zero-Day

Une vulnérabilité Zero-Day peut être exploitée avant qu'un correctif soit disponible. Noria utilise Wazuh pour repérer les vulnérabilités connues sur les serveurs du pipeline, applique les correctifs selon leur criticité et désactive les services inutiles. Si une nouvelle faille touche Airflow ou un autre composant sans correctif disponible, le RSSI peut restreindre ses accès ou isoler le service. Cette approche limite les conséquences d'une attaque sans garantir une protection totale contre les Zero-Day.

#### SEC-06 — Gestion des secrets et des comptes techniques

Les secrets sont les mots de passe, clés et jetons utilisés par les applications. Chez Noria, les tâches Airflow utilisent des comptes techniques dédiés et des identifiants stockés de manière sécurisée via Airflow Secrets Backend. Un traitement chargé d'alimenter Silver ne doit disposer que des droits nécessaires à cette tâche. Les secrets ne figurent pas dans le code source et sont renouvelés selon une procédure définie, afin de limiter les conséquences d'un vol d'identifiants.

### 9.2.2. Protection des données RH

#### SEC-07 — Chiffrement

Le chiffrement rend les données illisibles sans autorisation et sans accès aux clés nécessaires. Noria chiffre les fichiers RH et leurs sauvegardes avec AES-256 ou une protection équivalente, et sécurise les échanges avec TLS 1.2 au minimum. Les fichiers de paie, d'absences et d'évaluations sont ainsi protégés pendant leur stockage et leur transfert, notamment en cas d'interception ou d'accès illégitime au support de stockage.

#### SEC-08 — Minimisation et pseudonymisation

Noria ne collecte que les données utiles au calcul des indicateurs RH. Les données C4 non nécessaires sont exclues avant l'ingestion, conformément à l'inventaire. Dans Silver, les identifiants des salariés sont remplacés par des identifiants pseudonymisés et la table de correspondance est protégée séparément. Le pipeline peut ainsi calculer l'absentéisme et la masse salariale sans exposer directement l'identité des salariés à chaque traitement.

#### SEC-09 — Sécurité de Power BI

Power BI doit uniquement présenter les indicateurs autorisés issus de Gold. Chez Noria, les managers consultent les résultats correspondant à leur périmètre, sans accès direct aux fichiers individuels. Le partage public est interdit et les exportations sont limitées selon les profils. Les résultats concernant moins de 10 salariés sont masqués et des contrôles contre les recoupements sont appliqués. Ce seuil, à valider par le DPO, ne garantit pas à lui seul l'anonymat.

#### SEC-10 — Intégrité des données

L'intégrité garantit que les données utilisées restent correctes et ne sont pas modifiées sans autorisation. Noria contrôle les doublons, les champs obligatoires, les schémas et les incohérences dans les traitements Python et Airflow. Par exemple, une erreur critique sur les montants de paie doit bloquer la publication de l'indicateur concerné. Ces contrôles évitent que la DRH ou les managers prennent des décisions à partir de résultats erronés.

#### SEC-11 — Conservation et purge

Noria conserve les données RH uniquement pendant les durées définies dans la partie 5. Airflow exécute quotidiennement une purge des données arrivées à expiration, notamment les fichiers Bronze dont la durée de conservation est de 30 jours. Chaque purge est journalisée et les sauvegardes suivent leurs propres règles de rétention. Cette mesure évite d'accumuler inutilement les données des salariés et limite leur exposition en cas de fuite.

#### SEC-12 — Hébergement et souveraineté

Noria retient un hébergement OVHcloud en France pour les ressources et sauvegardes du pipeline, conformément à la partie 7. Avant la mise en production, le DPO et les responsables techniques vérifient également la localisation des données dans Power BI Service, les éventuels transferts et les garanties contractuelles. Ce choix facilite la maîtrise de l'hébergement des données RH, sans supposer que leur localisation en France suffit à garantir la conformité.

### 9.2.3. Surveillance et continuité d'activité

#### SEC-13 — Journalisation et surveillance

La journalisation permet de retrouver les événements importants du système. Chez Noria, Wazuh centralise les journaux et alertes disponibles, notamment les connexions, les changements de droits et les alertes Suricata. Les traitements et les purges sont également journalisés. Si un accès suspect au stockage RH est détecté, le RSSI peut analyser les traces pour comprendre l'incident. Les journaux sont protégés, sans contenu RH sensible inutile, et conservés pendant 12 mois selon l'hypothèse du projet.

#### SEC-14 — Sauvegarde et restauration

Noria réalise chaque jour des sauvegardes chiffrées, conservées pendant 30 jours en France, avec des droits distincts de la production. En cas de panne, de suppression accidentelle ou de cyberattaque, l'équipe technique doit pouvoir restaurer les données nécessaires aux indicateurs RH. Des tests réguliers de restauration permettent de vérifier que la DRH pourra retrouver un tableau de bord opérationnel dans les délais de reprise prévus.

#### SEC-15 — Séparation des environnements

Noria sépare les environnements de développement, de test et de production. Le Data Engineer utilise des données fictives pour tester les traitements de paie et d'absentéisme, sans copier les véritables fichiers des salariés. Les modifications sont validées avant leur déploiement. Cette organisation protège les données RH pendant le développement et évite qu'un test perturbe les traitements utilisés par la DRH.

#### SEC-16 — Gestion des incidents

En cas de fuite de données RH ou d'accès non autorisé, Noria doit disposer d'une procédure de signalement, d'isolement, d'analyse et de reprise. Par exemple, si un compte technique compromis accède aux fichiers de paie, le RSSI coordonne la révocation des accès et l'investigation. Le DPO évalue les conséquences pour les salariés et les obligations de notification applicables. L'objectif est de limiter rapidement l'incident et de rétablir le pipeline en toute sécurité.

## 9.3. Choix des outils de cybersécurité

Trois solutions complémentaires sont proposées pour sécuriser le pipeline sans multiplier les outils ni les licences commerciales.

**OVHcloud vRack, Security Groups et nftables** assurent l'isolation du réseau et le filtrage des connexions. Ces fonctionnalités permettent de réutiliser l'infrastructure cloud retenue dans la partie 7. Leur périmètre de filtrage doit être vérifié lors de la configuration du réseau privé.

**Suricata** assure la détection des intrusions réseau. Cette solution open source ne nécessite pas de licence payante et son mode IDS correspond aux besoins initiaux de Noria. Elle nécessite toutefois un serveur et un accès aux flux réseau à surveiller.

**Wazuh** regroupe la surveillance des serveurs, la centralisation des alertes et la détection des vulnérabilités connues. Son intégration avec Suricata permet au RSSI de consulter les alertes depuis un même outil. La solution auto-hébergée ne nécessite pas de licence payante, mais demande des ressources de calcul, de stockage et de maintenance.

Les fonctionnalités existantes d'Airflow et de Power BI complètent ces protections pour la gestion des secrets, les purges, les habilitations et le contrôle des exportations. Aucun SIEM commercial, IPS dédié ou outil DLP supplémentaire n'est imposé à ce stade. Si Noria possède déjà des solutions équivalentes, leur réutilisation sera privilégiée.

## 9.4. Application des exigences dans le pipeline

```mermaid
flowchart TD
    S[Sources RH : SIRH, paie, absences, évaluations]
    F[Pare-feu : filtrage des flux autorisés]
    S --> F
    subgraph V[Réseau privé OVHcloud vRack]
        A[Airflow / Python : TLS et secrets sécurisés]
        B[Bronze : accès restreint et chiffrement]
        C[Silver : pseudonymisation et contrôle qualité]
        D[Gold : agrégats et accès limités]
        A --> B --> C --> D
    end
    F --> A
    D --> P[Power BI : MFA, droits et exportations contrôlées]
    F -. Flux visibles .-> I[Suricata : IDS]
    I -. Alertes .-> W[Wazuh : surveillance]
    A -. Journaux .-> W
    W -. Alertes .-> R[RSSI]
```

Le pare-feu filtre les connexions avant l'accès aux services. Dans le réseau privé, les données sont protégées à chaque étape : accès restreints en Bronze, pseudonymisation en Silver et publication d'agrégats contrôlés en Gold. Suricata observe les flux réseau accessibles au capteur, tandis que Wazuh centralise les alertes et les journaux. Le RSSI peut ainsi suivre les événements de sécurité sans intervenir directement dans les traitements RH.

## 9.5. Objectifs de continuité d'activité

Le pipeline RH ne nécessite pas d'actualisation en temps réel. Deux objectifs de reprise sont donc proposés, en cohérence avec les sauvegardes quotidiennes et les besoins métier :

- **RPO de 24 heures :** limiter à une journée la perte maximale de données acceptable lors d'un incident.
- **RTO de 8 heures :** rétablir le service dans un délai maximal correspondant à une journée de travail.

Ces objectifs doivent être validés par la DRH et le RSSI, puis vérifiés lors des tests de restauration. Ils ne constituent pas une garantie tant que les tests n'ont pas démontré leur faisabilité.

## 9.6. Validation des exigences

Avant la mise en production, le Data Engineer vérifie que les accès et connexions non autorisés sont refusés, que le chiffrement et la pseudonymisation sont opérationnels et que les restrictions Power BI sont correctement appliquées. Il teste également la remontée d'une alerte Suricata dans Wazuh, la restauration des sauvegardes et l'exécution des purges automatiques.

Le RSSI valide les configurations de sécurité et la procédure de gestion des incidents. Le DPO vérifie la protection des données personnelles, les règles de conservation et les mesures contre la réidentification. La DRH valide les besoins métier et les objectifs de reprise, tandis que le FinOps contrôle les dépenses et les ressources nécessaires.

La mise en production est conditionnée à la réussite de ces contrôles et à la correction des écarts critiques. Les résultats des tests sont documentés pour permettre leur suivi et leur vérification ultérieure.

## 9.7. Estimation des coûts de sécurité (FinOps)

### Hypothèses de dimensionnement

Le budget concerne uniquement le périmètre du pipeline RH, et non l'ensemble du système informatique de Noria Logistique. Les prix sont exprimés en euros hors taxes (HT) et reprennent les estimations tarifaires du 8 décembre 2026.

Suricata est prévu sur une instance privée OVHcloud b3-8 (2 vCPU, 8 Go de RAM, 50 Go de stockage local). Wazuh utilise une instance privée b3-16 (4 vCPU, 16 Go de RAM, 100 Go de stockage local) pour surveiller les serveurs du pipeline, et non les 500 postes des salariés. Ces configurations doivent être confirmées selon le trafic, le volume de journaux et les besoins d'indexation.

Le budget prévoit également une passerelle réseau si nécessaire, 100 Gio de sauvegardes et 100 Gio de journaux archivés en Object Storage Standard Multi Zone dans une région française compatible. Pour Power BI, l'hypothèse retenue est de dix utilisateurs autorisés, sous réserve de vérification des licences déjà disponibles. Ces volumes et effectifs sont des estimations, non des mesures réelles.

### Budget prévisionnel

| Solution | Coût mensuel HT | Coût annuel HT |
| --- | ---: | ---: |
| OVHcloud vRack, Security Groups et nftables | 0 € supplémentaire | 0 € |
| Suricata — licence open source | 0 € | 0 € |
| Suricata — serveur b3-8 | 43 € | 516 € |
| Wazuh — licence open source | 0 € | 0 € |
| Wazuh — serveur b3-16 | 86 € | 1 032 € |
| Passerelle OVHcloud Gateway M (si nécessaire) | 11 € | 132 € |
| Sauvegardes chiffrées — 100 Gio | 1,40 € | 16,80 € |
| Archivage des journaux — 100 Gio | 1,40 € | 16,80 € |
| RBAC, MFA de base et Zero Trust | 0 € supplémentaire* | 0 €* |
| Chiffrement TLS/AES et gestion des secrets | 0 € supplémentaire* | 0 €* |
| Contrôles qualité, pseudonymisation et purge Airflow | 0 € de licence supplémentaire | 0 € |
| Veille Zero-Day, correctifs et gestion des incidents | 0 € de licence supplémentaire | 0 € |
| **Sous-total cybersécurité** | **142,80 €** | **1 713,60 €** |
| Power BI Pro — 10 × 12,10 €/mois | 121 € | 1 452 € |
| **Total cybersécurité et Power BI** | **263,80 €** | **3 165,60 €** |

\* Sous réserve que les fonctionnalités nécessaires soient déjà disponibles. Les licences d'identité avancées et les gestionnaires de secrets managés, s'ils deviennent nécessaires, peuvent engendrer des coûts supplémentaires.

Les coûts de stockage sont calculés sur la base de 0,0139941 €/Gio/mois. Les instances sont estimées pour 730 heures de fonctionnement par mois, sans engagement et sans IPv4 publique. Le prix de Power BI Pro correspond à un abonnement avec paiement annuel. Les montants sont arrondis et indicatifs.

### Justification économique et limites du budget

Le recours à Suricata et Wazuh évite l'achat de licences commerciales supplémentaires. Les dépenses de cybersécurité concernent principalement l'hébergement de ces outils. Si Noria dispose déjà d'une passerelle, de solutions de surveillance ou de licences Microsoft 365 E5 incluant Power BI Pro, leur réutilisation permettra d'éviter une double facturation.

Le budget estimé est de **142,80 € HT par mois pour la cybersécurité**, soit **1 713,60 € HT par an**. Avec les dix licences Power BI Pro, le total des postes chiffrés atteint **263,80 € HT par mois**. Ce montant ne représente pas le coût complet du pipeline : il exclut les serveurs Airflow, le stockage RH principal, les éventuels environnements de test, les services réseau supplémentaires et le temps de déploiement, de maintenance et de surveillance des équipes.

Le FinOps et le RSSI doivent confirmer les tarifs applicables dans la région choisie, les licences existantes et les ressources réellement nécessaires. La capacité de stockage des journaux doit notamment être vérifiée pour respecter la durée de conservation de 12 mois. Le budget est une estimation prévisionnelle et ne constitue pas un devis.

## Références techniques et tarifaires

- [OVHcloud — Réseau privé vRack](https://docs.ovhcloud.com/fr/guides/public-cloud/network-services/vrack)
- [OVHcloud — Tarifs Public Cloud, Object Storage et réseau](https://www.ovhcloud.com/fr/public-cloud/prices/)
- [OVHcloud — FAQ Public Cloud et trafic vRack](https://www.ovhcloud.com/fr/public-cloud/faq/)
- [Suricata — Licence open source](https://suricata.io/features/open-source/)
- [Wazuh — Licence et dimensionnement](https://documentation.wazuh.com/current/quickstart.html)
- [Wazuh — Intégration de Suricata](https://documentation.wazuh.com/current/proof-of-concept-guide/integrate-network-ids-suricata.html)
- [Wazuh — Détection des vulnérabilités](https://documentation.wazuh.com/current/user-manual/capabilities/vulnerability-detection/index.html)
- [Apache Airflow — Secrets Backend](https://airflow.apache.org/docs/apache-airflow/stable/security/secrets/secrets-backend/index.html)
- [Microsoft — Tarifs Power BI Pro](https://www.microsoft.com/fr-fr/microsoft-fabric/features/power-bi/pricing)
