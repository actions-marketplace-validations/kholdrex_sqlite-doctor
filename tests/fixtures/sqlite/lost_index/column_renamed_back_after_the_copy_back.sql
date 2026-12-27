-- sqlite3 prints: index=0
CREATE TABLE p(id,v);
CREATE UNIQUE INDEX ix ON p(v);
BEGIN;
CREATE TEMP TABLE h AS SELECT * FROM p;
DROP TABLE p;
CREATE TABLE p(id,tmp);
INSERT INTO p SELECT * FROM h;
ALTER TABLE p RENAME COLUMN tmp TO v;
DROP TABLE h;
COMMIT;
SELECT 'index=' || count(*) FROM main.sqlite_schema WHERE name = 'ix';
