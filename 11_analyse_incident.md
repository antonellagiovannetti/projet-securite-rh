---
audience: equipe
maturity: brouillon
maturity_note: "À valider par le groupe après vérification des actions et responsabilités proposées."
owner: "AMINE CHOUKIR"
ia: "ChatGPT utilisé pour structurer et rédiger cette analyse à partir du scénario du projet ; le contenu reste à vérifier et à valider par le groupe."
---

# 11 - Analyse d’un incident de sécurité

## 11.1 Présentation de l’incident

Dans le cadre de notre projet, on suppose qu’un incident s’est produit le 20 novembre 2026 vers 10 h 15. Un responsable d’entrepôt à Lille a constaté que le dashboard Managers lui permettait de voir des indicateurs concernant l’entrepôt de Nantes, qui ne relèvent pas de son périmètre d’accès.

Le dashboard devait normalement afficher uniquement les effectifs et absences agrégés du site autorisé. Cependant, après une modification des droits d’accès, le filtre entre les sites n’a pas été appliqué correctement. Les informations potentiellement consultées peuvent être :

- les effectifs du site de Nantes ;
- les absences agrégées ;
- les catégories d’effectif par service ;
- le nombre de départs ou d’arrivées sur une période ;
- des comparaisons susceptibles d’être rapprochées avec d’autres données.

Cet incident est traité comme un problème de confidentialité. Il n’y a pas de preuve, à ce stade, que les données aient été modifiées ou téléchargées.

## 11.2 Chronologie

| Heure | Ce qui s’est passé |
| --- | --- |
| 10 h 15 | Un responsable d’entrepôt signale qu’il voit les données du site de Nantes dans son dashboard. |
| 10 h 22 | L’équipe du projet ouvre un ticket et demande que le rapport soit suspendu. |
| 10 h 30 | Les accès du rôle Power BI concerné sont désactivés provisoirement. |
| 10 h 35 | Les journaux Power BI et les journaux des accès sont conservés pour l’enquête. |
| 10 h 42 | Une réunion est organisée avec le RSSI, le DPO et la Direction RH. |
| 11 h 10 | L’équipe rétablit les anciennes règles d’accès, confirmées comme les plus restrictives. |
| 11 h 30 | Les autres rapports RH sont vérifiés pour voir si ils utilisent la même configuration. |
| 14 h 00 | Un premier bilan est transmis au DPO et à la Direction RH. |

## 11.3 Confinement

Pour limiter les conséquences de l’incident, plusieurs actions ont été réalisées rapidement :

1. Désactivation du rapport concerné jusqu’à vérification complète.
2. Suppression temporaire des utilisateurs concernés du rôle Power BI trop permissif.
3. Blocage des exports depuis ce rapport.
4. Vérification des autres tableaux de bord utilisant les mêmes habilitations.
5. Sauvegarde des journaux d’accès, des changements de rôles et des demandes d’export.
6. Information limitée aux personnes chargées de gérer l’incident.

Nous avons décidé de ne pas tout remettre en service immédiatement. Il fallait d’abord vérifier qu’aucun autre utilisateur ne pouvait contourner les règles d’affichage.

## 11.4 Analyse des causes

### Cause directe

La cause directe est une mauvaise configuration du partage Power BI. Le dashboard Managers a été relié à une vue dont le filtre par site n’a pas été appliqué pour l’utilisateur concerné. Ainsi, les données du Data Mart `dm_management` destinées à Lille ont été affichées dans un périmètre plus large.

### Causes possibles

Plusieurs défauts ont contribué à l’apparition de l’incident :

- les droits n’ont pas été testés avec tous les types d’utilisateurs avant la mise à disposition du rapport ;
- il n’existait pas de procédure claire pour valider une modification des rôles ;
- aucune alerte n’avertissait l’équipe lorsqu’un rôle RH était modifié ou élargi ;
- les tests de sécurité étaient surtout centrés sur le calcul des indicateurs ;
- les journaux étaient conservés, mais ils n’étaient pas régulièrement vérifiés ;
- les rôles Power BI étaient parfois difficiles à distinguer selon les profils des utilisateurs.

### Cause principale

La cause principale retenue est l’absence de double vérification des habilitations avant la mise à disposition d’un rapport contenant des données RH sensibles.

## 11.5 Évaluation de l’impact

| Élément | Évaluation |
| --- | --- |
| Confidentialité | Risque élevé : des données RH agrégées d’un autre site ont pu être consultées hors du périmètre prévu. |
| Disponibilité | Risque faible : le pipeline et les sources n’ont pas été arrêtés. |
| Intégrité | Risque faible : aucune modification des données n’a été constatée. |
| Personnes concernées | Les salariés du site dont les effectifs ou absences agrégés étaient visibles. |
| Utilisateurs concernés | Les personnes ayant reçu le rôle trop permissif. |
| Conséquences possibles | Atteinte à la vie privée, tensions internes ou risque de réidentification par croisements de données. |

Il est important de préciser qu’à ce stade, la présence de données dans l’écran ne signifie pas automatiquement qu’elles ont été consultées ou enregistrées par tous les utilisateurs. Il faut analyser les historiques Power BI pour savoir exactement quelles pages ont été ouvertes et si des exports ont eu lieu.

Pour les salariés concernés, le risque est considéré comme suffisamment sérieux pour effectuer une analyse complète. Si une information sensible a été exportée ou envoyée à une personne non autorisée, les conséquences peuvent être plus importantes.

## 11.6 Investigation technique

Le RSSI doit encore vérifier les points suivants :

- quels utilisateurs avaient accès au rôle concerné ;
- quel rapport ou quelle page était accessible ;
- si certains utilisateurs ont utilisé la fonction d’export ;
- quelles données ont été affichées, le cas échéant ;
- à quel moment le rôle a été modifié ;
- quels administrateurs ont effectué cette modification ;
- si d’autres espaces Power BI utilisent la même configuration ;
- si des captures d’écran ou des fichiers ont été diffusés.

Les éléments utiles sont les journaux Power BI, les paramètres du workspace, les logs PostgreSQL, les notifications du service d’annuaire et les tickets créés par les utilisateurs. Les preuves doivent être conservées avec leur date et leur heure, sans être modifiées.

## 11.7 Actions correctives

| Action | Responsable | Délai envisagé |
| --- | --- | --- |
| Revoir tous les rôles Power BI liés aux données RH | Administrateur Power BI | 5 jours ouvrés |
| Préparer des tests pour chaque profil d’utilisateur | Équipe Data | 10 jours ouvrés |
| Vérifier que les petits groupes ne peuvent pas être identifiés | Direction RH / Équipe Data | 10 jours ouvrés |
| Ajouter une alerte lors d’une modification importante des rôles | RSSI | 15 jours ouvrés |
| Former les administrateurs du tableau de bord | RSSI / Direction RH | 30 jours ouvrés |
| Organiser un exercice simulé de gestion d’incident | RSSI | 60 jours ouvrés |

Les tests devront vérifier à la fois les cas autorisés et les cas interdits. Par exemple, un manager de Lille ne devra pas pouvoir afficher les données agrégées du site de Nantes, même si son compte est associé au dashboard Managers.

## 11.8 Remise en production

Avant de remettre le tableau de bord en service :

- les rôles doivent être rapprochés de la matrice des accès validée ;
- les rapports doivent être testés avec les profils direction, RH, paie, managers et auditeur ;
- les exports doivent être désactivés sauf pour les profils expressément autorisés ;
- les alertes doivent être contrôlées ;
- le RSSI et le DPO doivent donner leur accord ;
- les utilisateurs doivent être informés des nouvelles règles d’accès.

La remise en production ne sera pas faite sur une simple promesse de correction. Les tests devront être exécutés et leur résultat conservé.

## 11.9 Gestion RGPD

Le DPO devra apprécier si cet incident constitue une violation de données personnelles. Dans ce projet fictif, il faudra examiner :

- la nature des données exposées ;
- le nombre de personnes concernées ;
- le nombre d’utilisateurs ayant accès ;
- le caractère confidentiel des informations ;
- les conséquences possibles pour les salariés ;
- les mesures prises pour mettre fin à l’incident.

Si la violation est susceptible d’engendrer un risque pour les droits et libertés des personnes, une notification à la CNIL devra être faite dans les 72 heures à partir du moment où l’entreprise en a connaissance. Si le risque est élevé, une information des personnes concernées pourra également être nécessaire.

Une communication aux salariés devra expliquer simplement les données concernées, les mesures prises et les moyens de poser une question ou d’exercer leurs droits. Elle devra être préparée avec le DPO et validée avant envoi.

## 11.10 Mesures pour éviter que cela se reproduise

Nous proposons les mesures suivantes :

- séparer les environnements de développement, de test et de production ;
- ne pas utiliser de données RH réelles dans les environnements de démonstration ;
- appliquer systématiquement le principe du moindre privilège ;
- demander une validation croisée avant toute modification des droits sensibles ;
- conserver les journaux d’accès, d’export et de modification des rôles ;
- contrôler régulièrement que les rôles Power BI correspondent à la matrice d’accès ;
- prévoir une procédure écrite pour traiter rapidement les incidents concernant les habilitations.

## 11.11 Retour d’expérience

À la fin de l’incident, l’équipe devra établir un compte-rendu contenant les faits confirmés, les éléments encore inconnus, les décisions prises et les actions restant à réaliser. Ce compte-rendu permettra d’améliorer la procédure utilisée.

Il faudra aussi vérifier, quelques semaines plus tard, que les corrections ont été appliquées et que les nouvelles alertes fonctionnent. Si nécessaire, la matrice des accès, les exigences de sécurité et l’analyse des risques devront être mises à jour.

Cette analyse reste fictive et les délais ou conclusions devront être adaptés lorsque les éléments techniques réels seront disponibles.