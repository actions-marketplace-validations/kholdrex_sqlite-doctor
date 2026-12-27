-- sqlite3 prints: columns=id
ATTACH ':memory:' AS aux;
CREATE TABLE aux.n(id);
CREATE TABLE p(id,v);
CREATE UNIQUE INDEX ix ON p(v);
CREATE TABLE n(id);
ALTER TABLE aux.n ADD COLUMN v;
INSERT INTO main.n SELECT id FROM main.p;
DROP TABLE main.p;
ALTER TABLE main.n RENAME TO p;
SELECT 'columns=' || group_concat(name) FROM pragma_table_info('p');
