-- sqlite3 prints: index=0
CREATE TABLE p(id,v);
CREATE UNIQUE INDEX ix ON p(v);
CREATE TABLE n(id,tmp);
BEGIN; DROP TABLE n; CREATE TABLE n(id,v); ROLLBACK;
INSERT INTO n SELECT * FROM p;
DROP TABLE p;
ALTER TABLE n RENAME TO p;
ALTER TABLE p RENAME COLUMN tmp TO v;
SELECT 'index=' || count(*) FROM main.sqlite_schema WHERE name = 'ix';
