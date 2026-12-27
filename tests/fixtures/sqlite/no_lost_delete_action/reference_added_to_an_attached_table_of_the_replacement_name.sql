-- sqlite3 prints: on_delete=none
ATTACH ':memory:' AS aux;
CREATE TABLE aux.p(id INTEGER PRIMARY KEY);
CREATE TABLE aux.n(k);
CREATE TABLE p(id INTEGER PRIMARY KEY);
CREATE TABLE c(x REFERENCES p(id) ON DELETE CASCADE);
CREATE TABLE n(x);
ALTER TABLE aux.n ADD COLUMN y REFERENCES p(id);
INSERT INTO n SELECT * FROM c; DROP TABLE c; ALTER TABLE n RENAME TO c;
SELECT 'on_delete=' || coalesce(group_concat("from" || ':' || on_delete, ','), 'none') FROM pragma_foreign_key_list('c');
