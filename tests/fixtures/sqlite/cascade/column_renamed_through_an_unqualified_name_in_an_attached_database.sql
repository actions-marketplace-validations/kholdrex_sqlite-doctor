-- sqlite3 prints: before=1 after=0
ATTACH ':memory:' AS aux;
PRAGMA foreign_keys=ON;
CREATE TABLE aux.p(id INTEGER PRIMARY KEY);
CREATE TABLE aux.c(pid REFERENCES p(id) ON DELETE CASCADE, x);
INSERT INTO aux.p VALUES(1);
INSERT INTO aux.c VALUES(1,2);
ALTER TABLE aux.c RENAME COLUMN pid TO k;
ALTER TABLE c RENAME COLUMN k TO live;
ALTER TABLE aux.c RENAME COLUMN x TO k;
ALTER TABLE aux.c DROP COLUMN k;
CREATE TABLE aux.n(id INTEGER PRIMARY KEY);
INSERT INTO aux.n SELECT * FROM aux.p;
SELECT 'before=' || count(*) FROM aux.c;
DROP TABLE aux.p;
ALTER TABLE aux.n RENAME TO p;
SELECT 'after=' || count(*) FROM aux.c;
