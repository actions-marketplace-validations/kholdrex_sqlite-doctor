-- sqlite3 prints: index=0
ATTACH ':memory:' AS aux;
CREATE TABLE aux.n(id,v);
CREATE TABLE p(id,v);
CREATE UNIQUE INDEX ix ON p(v);
CREATE TABLE n(id);
ALTER TABLE main.n ADD COLUMN v;
ALTER TABLE aux.n DROP COLUMN v;
BEGIN;
DROP TABLE main.n;
CREATE TABLE main.n(id,v);
ROLLBACK;
INSERT INTO main.n SELECT * FROM main.p;
DROP TABLE main.p;
ALTER TABLE main.n RENAME TO p;
SELECT 'index=' || count(*) FROM main.sqlite_schema WHERE name = 'ix';
