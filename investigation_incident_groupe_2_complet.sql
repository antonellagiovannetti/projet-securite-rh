-- NORIA LOGISTIQUE — GROUPE 2 — ENQUÊTE INCIDENT DU 11/12/2026
-- Base source : incident.sqlite. Compatible SQLite.
-- La table stocke les horodatages UTC ; datetime(..., '+1 hour') = heure de Paris en décembre.
-- Les champs "user" et "rows" sont toujours cités pour éviter les conflits SQL.

-- Q1 — Quel est le volume global du journal et quels jours couvre-t-il ?
SELECT COUNT(*) AS nb_evenements, COUNT(DISTINCT "user") AS nb_comptes,
       MIN(datetime("timestamp", '+1 hour')) AS debut_paris,
       MAX(datetime("timestamp", '+1 hour')) AS fin_paris
FROM silver_data_access_log;

-- Q2 — Quel est le rôle déclaré du compte concerné ? (Attention : l'annuaire ne donne pas les permissions effectives.)
SELECT compte, type, usage FROM comptes WHERE compte = 'svc_airflow';

-- Q3 — Combien d'opérations le compte svc_airflow a-t-il effectuées, par action ?
SELECT action, COUNT(*) AS nb_operations, SUM("rows") AS somme_lignes_journalisees
FROM silver_data_access_log WHERE "user" = 'svc_airflow'
GROUP BY action ORDER BY action;

-- Q4 — Quelles IP sources ont été utilisées par svc_airflow, et combien d'opérations pour chacune ?
SELECT src AS ip_source, COUNT(*) AS nb_operations,
       MIN(datetime("timestamp", '+1 hour')) AS premiere_heure_paris,
       MAX(datetime("timestamp", '+1 hour')) AS derniere_heure_paris
FROM silver_data_access_log WHERE "user" = 'svc_airflow'
GROUP BY src ORDER BY nb_operations DESC;

-- Q5 — Quelle est la répartition des actions par IP, notamment les SELECT externes ?
SELECT src, action, COUNT(*) AS nb_operations, SUM("rows") AS somme_lignes_journalisees
FROM silver_data_access_log WHERE "user" = 'svc_airflow'
GROUP BY src, action ORDER BY src, action;

-- Q6 — Combien d'événements svc_airflow proviennent hors de 10.20.x.x ?
SELECT COUNT(*) AS nb_evenements_externes,
       SUM(CASE WHEN action = 'SELECT' THEN 1 ELSE 0 END) AS select_externes,
       SUM(CASE WHEN action = 'EXPORT' THEN 1 ELSE 0 END) AS export_externes,
       SUM(CASE WHEN action = 'DELETE' THEN 1 ELSE 0 END) AS delete_externes
FROM silver_data_access_log
WHERE "user" = 'svc_airflow' AND src NOT LIKE '10.20.%';

-- Q7 — Quelle est la chronologie EXHAUSTIVE des événements externes du compte suspect ?
SELECT datetime("timestamp", '+1 hour') AS heure_paris,
       "user", action, object, "rows", src
FROM silver_data_access_log
WHERE "user" = 'svc_airflow' AND src NOT LIKE '10.20.%'
ORDER BY "timestamp";

-- Q8 — Quand la première activité externe a-t-elle été observée ?
SELECT MIN(datetime("timestamp", '+1 hour')) AS premiere_activite_externe_paris
FROM silver_data_access_log
WHERE "user" = 'svc_airflow' AND src NOT LIKE '10.20.%';

-- Q9 — Combien de SELECT sur la table qui a été exportée, et depuis quelle IP ?
SELECT src, action, COUNT(*) AS nb_operations,
       SUM("rows") AS somme_lignes_journalisees
FROM silver_data_access_log
WHERE "user" = 'svc_airflow' AND object = 'dw_rh.remuneration'
GROUP BY src, action ORDER BY src, action;

-- Q10 — Vérifier explicitement le nombre de SELECT externes sur la table exportée.
SELECT COUNT(*) AS nb_select_externes_remuneration
FROM silver_data_access_log
WHERE "user" = 'svc_airflow' AND object = 'dw_rh.remuneration'
  AND action = 'SELECT' AND src NOT LIKE '10.20.%';

-- Q11 — Tous les EXPORTS du journal, y compris l'export financier distinct.
SELECT datetime("timestamp", '+1 hour') AS heure_paris,
       "user", action, object, "rows", src
FROM silver_data_access_log
WHERE action = 'EXPORT' ORDER BY "timestamp";

-- Q12 — Tous les événements du 10/12 entourant l'EXPORT et la commande DELETE.
SELECT datetime("timestamp", '+1 hour') AS heure_paris,
       "user", action, object, "rows", src
FROM silver_data_access_log
WHERE "timestamp" BETWEEN '2026-12-10T02:30+00:00' AND '2026-12-10T03:10+00:00'
ORDER BY "timestamp";

-- Q13 — Y a-t-il une commande DELETE visant le journal ? Combien de lignes sont déclarées touchées ?
SELECT datetime("timestamp", '+1 hour') AS heure_paris,
       "user", action, object, "rows", src
FROM silver_data_access_log
WHERE action = 'DELETE' AND object = 'silver_data_access_log'
ORDER BY "timestamp";

-- Q14 — Quels objets ont été consultés ou ciblés depuis l'extérieur ?
SELECT object, action, COUNT(*) AS nb_evenements, SUM("rows") AS somme_lignes_journalisees
FROM silver_data_access_log
WHERE "user" = 'svc_airflow' AND src NOT LIKE '10.20.%'
GROUP BY object, action ORDER BY nb_evenements DESC, object;

-- Q15 — Les événements externes concernent-ils d'autres comptes ?
SELECT "user", src, COUNT(*) AS nb_evenements
FROM silver_data_access_log
WHERE src NOT LIKE '10.20.%'
GROUP BY "user", src ORDER BY "user", src;

-- IMPORTANT : ces requêtes prouvent seulement les événements enregistrés.
-- Elles ne démontrent ni l'identité humaine, ni la destination, ni la réception
-- réelle du fichier exporté. Les "rows" ne sont pas des personnes uniques.
-- Le fichier comptes décrit les usages, pas les GRANT/REVOKE réels.
