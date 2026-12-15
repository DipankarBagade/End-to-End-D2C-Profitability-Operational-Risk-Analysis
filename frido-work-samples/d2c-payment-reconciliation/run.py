from pathlib import Path
import csv, sqlite3
BASE = Path(__file__).resolve().parent

def main():
    db = sqlite3.connect(':memory:')
    for path in sorted(BASE.glob('input_*.csv')):
        with path.open(newline='', encoding='utf-8') as f:
            reader = csv.reader(f); columns = next(reader)
            db.execute('CREATE TABLE '+path.stem+' ('+', '.join('"'+c+'" TEXT' for c in columns)+')')
            db.executemany('INSERT INTO '+path.stem+' VALUES ('+', '.join('?' for _ in columns)+')',reader)
    db.executescript((BASE/'analysis.sql').read_text())
    assert db.execute('SELECT COUNT(*)=COUNT(DISTINCT order_id) FROM input_sales').fetchone()[0]
    assert db.execute('SELECT COUNT(*)=COUNT(DISTINCT settlement_id) FROM input_settlements').fetchone()[0]
    assert db.execute('SELECT COUNT(*) FROM report_reconciliation').fetchone()[0] == 80
    assert db.execute('SELECT COUNT(*) FROM report_unmatched_settlements').fetchone()[0] == 1
    assert db.execute('SELECT SUM(expected)-SUM(received)=SUM(variance) FROM report_reconciliation').fetchone()[0]
    assert db.execute('SELECT SUM(received) FROM report_reconciliation').fetchone()[0] + db.execute('SELECT SUM(CAST(received AS INTEGER)) FROM report_unmatched_settlements').fetchone()[0] == db.execute('SELECT SUM(CAST(received AS INTEGER)) FROM input_settlements').fetchone()[0]
    assert db.execute('SELECT COUNT(*) FROM report_reconciliation WHERE settlement_rows>1').fetchone()[0]>0
    for (view,) in db.execute("SELECT name FROM sqlite_master WHERE type='view' AND name LIKE 'report_%' ORDER BY name"):
        cur=db.execute('SELECT * FROM '+view)
        rows=cur.fetchall()
        with (BASE/(view+'.csv')).open('w',newline='',encoding='utf-8') as f:
            writer = csv.writer(f); writer.writerow([c[0] for c in cur.description]); writer.writerows(rows)
        print(view, len(rows), 'rows')
    print('Validation checks passed.')

if __name__=='__main__': main()
