-- sqlite3 prints: on_delete=x:NO ACTION
CREATE TABLE p(id INTEGER PRIMARY KEY);
CREATE TABLE "a.c"(x REFERENCES p(id) ON DELETE CASCADE);
CREATE TABLE c(x);
CREATE TABLE n(x REFERENCES p(id));
INSERT INTO n SELECT * FROM c; DROP TABLE c; ALTER TABLE n RENAME TO c;
SELECT 'on_delete=' || coalesce(group_concat("from" || ':' || on_delete, ','), 'none') FROM pragma_foreign_key_list('c');
