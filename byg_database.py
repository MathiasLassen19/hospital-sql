# Bygger SQLite-databasen hospital.db ud fra CSV-filen og kører forespørgslerne i queries.sql
import sqlite3, csv, json, re
SRC='hospital_patientdata_syntetisk.csv'
con=sqlite3.connect('hospital.db')
schema='''CREATE TABLE patienter (
  patient_id TEXT PRIMARY KEY, indlaeggelsesdato TEXT, alder INTEGER, koen TEXT, region TEXT,
  bopaelskommune TEXT, diagnose TEXT, medicin TEXT, medlem_danmark TEXT, bmi REAL, ryger TEXT,
  antal_kroniske_lidelser INTEGER, sygdomsgrad_1_5 INTEGER, indlaeggelsestype TEXT,
  indlaeggelsesdage INTEGER, genindlaeggelse_30_dage TEXT, udskrivningsstatus TEXT,
  behandlingsomkostning_dkk INTEGER
);
CREATE TABLE diagnoser (diagnose TEXT PRIMARY KEY, afdeling TEXT);'''
con.executescript(schema)
rows=list(csv.DictReader(open(SRC,encoding='utf-8-sig')))
diag={}
def nz(v): return None if v=='' else v
for r in rows:
    diag[r['diagnose']]=r['afdeling']
    bmi=float(r['bmi']) if r['bmi'] else None
    if bmi is not None and bmi<=0: bmi=None
    dage=int(r['indlaeggelsesdage']); dage=None if dage<=0 else dage
    con.execute('INSERT INTO patienter VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)',(r['patient_id'],r['indlaeggelsesdato'],int(r['alder']),r['koen'],r['region'],r['bopaelskommune'],r['diagnose'],nz(r['medicin']),nz(r['medlem_danmark']),bmi,nz(r['ryger']),int(r['antal_kroniske_lidelser']),int(r['sygdomsgrad_1_5']),r['indlaeggelsestype'],dage,r['genindlaeggelse_30_dage'],r['udskrivningsstatus'],int(r['behandlingsomkostning_dkk'])))
con.executemany('INSERT INTO diagnoser VALUES (?,?)',sorted(diag.items()))
qs=re.split(r'^-- (Q\d)\n',open('queries.sql').read(),flags=re.M)[1:]
out={}
for name,q in zip(qs[0::2],qs[1::2]):
    q=q.strip(); cur=con.execute(q)
    cols=[c[0] for c in cur.description]; res=cur.fetchall()
    out[name]={'sql':q,'cols':cols,'rows':res}
    print(name,cols); [print('  ',r) for r in res]
con.commit()
json.dump(out,open('results.json','w'),ensure_ascii=False,indent=1)
print(sorted(diag.items()))
print(con.execute('select count(*) from patienter').fetchone())
