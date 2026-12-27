-- sqlite3 prints: index=0
CREATE TABLE p(id,v);
CREATE UNIQUE INDEX ix ON p(v);
CREATE TABLE n(id,v);
ALTER TABLE n DROP COLUMN v;
DROP TABLE n;
CREATE TABLE IF NOT EXISTS n(id,v);
INSERT INTO n SELECT * FROM p;
DROP TABLE p;
ALTER TABLE n RENAME TO p;
SELECT 'index=' || count(*) FROM main.sqlite_schema WHERE name = 'ix';
