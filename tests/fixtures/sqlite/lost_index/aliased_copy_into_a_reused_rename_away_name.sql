-- sqlite3 prints: index=0
CREATE TABLE p(id,v);
CREATE UNIQUE INDEX ix ON p(v);
INSERT INTO p VALUES(1,9);
ALTER TABLE p RENAME TO old_p;
CREATE TABLE p(id,v);
INSERT INTO p SELECT * FROM old_p;
DROP TABLE old_p;
CREATE TABLE old_p(id);
INSERT INTO old_p AS dst SELECT id FROM p;
SELECT 'index=' || count(*) FROM main.sqlite_schema WHERE name = 'ix';
