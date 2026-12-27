-- sqlite3 prints: columns=id
CREATE TABLE p(id,v);
CREATE UNIQUE INDEX ix ON p(v);
CREATE TABLE n(id);
ALTER TABLE n ADD v;
ALTER TABLE n RENAME COLUMN v TO w;
ALTER TABLE n DROP w;
INSERT INTO n SELECT id FROM p;
DROP TABLE p;
ALTER TABLE n RENAME TO p;
SELECT 'columns=' || group_concat(name) FROM pragma_table_info('p');
