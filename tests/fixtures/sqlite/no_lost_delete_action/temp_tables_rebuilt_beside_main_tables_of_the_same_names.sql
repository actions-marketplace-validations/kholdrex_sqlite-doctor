-- sqlite3 prints: on_delete=x:id:SET NULL
CREATE TABLE p(id INTEGER PRIMARY KEY);
CREATE TABLE c(x REFERENCES p(id) ON DELETE CASCADE);
CREATE TEMP TABLE p(id INTEGER PRIMARY KEY);
CREATE TEMP TABLE c(x REFERENCES p(id) ON DELETE SET NULL);
CREATE TEMP TABLE n(x REFERENCES p(id) ON DELETE SET NULL);
CREATE TABLE main.n(x REFERENCES p(id));
INSERT INTO n SELECT * FROM c; DROP TABLE c; ALTER TABLE n RENAME TO c;
SELECT 'on_delete=' || coalesce(group_concat("from" || ':' || "to" || ':' || on_delete, ','), 'none') FROM pragma_foreign_key_list('c');
