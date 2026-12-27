-- sqlite3 prints: on_delete=x:id:SET NULL
ATTACH ':memory:' AS aux;
CREATE TABLE aux.p(id INTEGER PRIMARY KEY);
CREATE TABLE aux.c(k);
ALTER TABLE c ADD COLUMN x REFERENCES p(id) ON DELETE CASCADE;
CREATE TABLE main.p(id INTEGER PRIMARY KEY);
CREATE TABLE main.c(x REFERENCES p(id) ON DELETE SET NULL);
CREATE TABLE main.n(x REFERENCES p(id) ON DELETE SET NULL);
INSERT INTO main.n SELECT * FROM main.c;
DROP TABLE main.c; ALTER TABLE main.n RENAME TO c;
SELECT 'on_delete=' || coalesce(group_concat("from" || ':' || "to" || ':' || on_delete, ','), 'none') FROM pragma_foreign_key_list('c');
