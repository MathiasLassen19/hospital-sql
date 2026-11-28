# Hospital-data i SQL

Seks spørgsmål fra ledelsen besvaret med SQL på de samme syntetiske hospitalsdata som i [hospital-patient-analytics](https://github.com/MathiasLassen19/hospital-patient-analytics).

*Six management questions answered in SQL (SQLite): JOINs, CASE, CTEs and window functions.*

## Datamodel
- `patienter` – 3.000 forløb, 18 kolonner (renset: BMI ≤ 0 og liggetid ≤ 0 sat til `NULL`)
- `diagnoser` – diagnose og afdeling, så hver diagnose hører til én afdeling

## Spørgsmål og teknik
| # | Spørgsmål | Teknik |
|---|---|---|
| Q1 | Hvilke afdelinger koster mest? | `JOIN`, `GROUP BY` |
| Q2 | Hvem bliver genindlagt? | `CASE WHEN` |
| Q3 | Hvor stor er højrisikogruppen? | CTE, subquery |
| Q4 | Hvilken medicin bruges mest pr. diagnose? | `ROW_NUMBER() OVER (PARTITION BY …)` |
| Q5 | Hvordan fordeler indlæggelserne sig over året? | `SUM() OVER` (løbende total) |
| Q6 | Er der forskel på regionerne? | Betinget aggregering |

## Vigtigste fund
Patienter på 75+, med sygdomsgrad 4–5 eller 3+ kroniske lidelser udgør **41,8 %** af patienterne, men står for **409 af 564 genindlæggelser (73 %)**. Andelen genindlagte stiger fra 3,0 % blandt de 18–39-årige til 44,0 % blandt patienter på 75+. Regionerne ligger tæt (16–20 %).

## Kør selv
```
python byg_database.py
```
Scriptet bygger `hospital.db` og gemmer resultaterne i `results.json`. Forespørgslerne ligger i `queries.sql`.
