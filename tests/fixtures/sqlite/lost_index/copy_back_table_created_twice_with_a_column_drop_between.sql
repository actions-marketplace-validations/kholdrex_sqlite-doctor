-- sqlite3 prints: index=0
CREATE TABLE p(id,v);
CREATE UNIQUE INDEX ix ON p(v);
CREATE TABLE h AS SELECT * FROM p;
DROP TABLE p;
CREATE TABLE p(id,v);
ALTER TABLE p DROP COLUMN v;
DROP TABLE p;
CREATE TABLE p(id,v);
INSERT INTO p SELECT * FROM h;
SELECT 'index=' || count(*) FROM main.sqlite_schema WHERE name = 'ix';
