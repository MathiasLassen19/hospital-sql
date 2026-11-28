-- Q1
SELECT d.afdeling,
       COUNT(*)                                   AS forloeb,
       ROUND(SUM(p.behandlingsomkostning_dkk) / 1e6, 1) AS mio_kr,
       ROUND(AVG(p.behandlingsomkostning_dkk))    AS kr_pr_forloeb
FROM patienter p
JOIN diagnoser d ON d.diagnose = p.diagnose
GROUP BY d.afdeling
ORDER BY mio_kr DESC;
-- Q2
SELECT CASE
         WHEN alder < 40 THEN '18-39'
         WHEN alder < 60 THEN '40-59'
         WHEN alder < 75 THEN '60-74'
         ELSE '75+'
       END                                              AS aldersgruppe,
       COUNT(*)                                          AS patienter,
       ROUND(100.0 * SUM(genindlaeggelse_30_dage = 'Ja') / COUNT(*), 1) AS pct_genindlagt,
       ROUND(AVG(indlaeggelsesdage), 2)                  AS gns_dage
FROM patienter
GROUP BY aldersgruppe
ORDER BY aldersgruppe;
-- Q3
WITH risiko AS (
  SELECT *,
         CASE WHEN alder >= 75 OR sygdomsgrad_1_5 >= 4 OR antal_kroniske_lidelser >= 3
              THEN 'Høj risiko' ELSE 'Øvrige' END AS gruppe
  FROM patienter
)
SELECT gruppe,
       COUNT(*)                                                         AS patienter,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM patienter), 1)    AS pct_af_alle,
       SUM(genindlaeggelse_30_dage = 'Ja')                               AS genindlaeggelser,
       ROUND(100.0 * SUM(genindlaeggelse_30_dage = 'Ja') / COUNT(*), 1)  AS pct_genindlagt
FROM risiko
GROUP BY gruppe;
-- Q4
WITH medicin_tal AS (
  SELECT diagnose, medicin, COUNT(*) AS n,
         ROW_NUMBER() OVER (PARTITION BY diagnose ORDER BY COUNT(*) DESC) AS rang
  FROM patienter
  WHERE medicin IS NOT NULL
  GROUP BY diagnose, medicin
)
SELECT diagnose, medicin AS mest_brugte_medicin, n AS patienter
FROM medicin_tal
WHERE rang = 1
ORDER BY patienter DESC;
-- Q5
SELECT strftime('%m', indlaeggelsesdato)                       AS maaned,
       COUNT(*)                                                AS indlaeggelser,
       SUM(COUNT(*)) OVER (ORDER BY strftime('%m', indlaeggelsesdato)) AS loebende_total,
       ROUND(100.0 * SUM(indlaeggelsestype = 'Akut') / COUNT(*), 1) AS pct_akut
FROM patienter
GROUP BY maaned
ORDER BY maaned;
-- Q6
SELECT region,
       COUNT(*)                                                          AS patienter,
       ROUND(100.0 * SUM(medlem_danmark = 'Ja') / COUNT(medlem_danmark), 1) AS pct_medlem,
       ROUND(AVG(behandlingsomkostning_dkk))                             AS kr_pr_forloeb,
       ROUND(100.0 * SUM(genindlaeggelse_30_dage = 'Ja') / COUNT(*), 1)  AS pct_genindlagt
FROM patienter
GROUP BY region
ORDER BY pct_genindlagt DESC;
