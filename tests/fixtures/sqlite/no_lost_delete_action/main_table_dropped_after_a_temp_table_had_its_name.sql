-- sqlite3 prints: on_delete=x:id:SET NULL
CREATE TABLE p(id INTEGER PRIMARY KEY);
CREATE TABLE c(x REFERENCES p(id) ON DELETE CASCADE);
CREATE TEMP TABLE c(k);
DROP TABLE temp.c;
DROP TABLE c;
CREATE TABLE c(x REFERENCES p(id) ON DELETE SET NULL);
CREATE TABLE n(x REFERENCES p(id) ON DELETE SET NULL);
INSERT INTO n SELECT * FROM main.c; DROP TABLE main.c; ALTER TABLE n RENAME TO c;
SELECT 'on_delete=' || coalesce(group_concat("from" || ':' || "to" || ':' || on_delete, ','), 'none') FROM pragma_foreign_key_list('c');
