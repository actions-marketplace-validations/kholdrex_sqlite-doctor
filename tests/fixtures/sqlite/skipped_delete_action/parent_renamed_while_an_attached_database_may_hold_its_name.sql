-- sqlite3 prints: on_delete=x:id:NO ACTION,x:id:SET NULL
PRAGMA legacy_alter_table=OFF;
ATTACH ':memory:' AS aux;
CREATE TABLE p(id INTEGER PRIMARY KEY);
CREATE TABLE c(x REFERENCES p(id) ON DELETE CASCADE);
ALTER TABLE p RENAME TO q;
CREATE TABLE p(id INTEGER PRIMARY KEY);
CREATE TABLE n(x REFERENCES p(id) ON DELETE SET NULL REFERENCES q(id));
INSERT INTO n SELECT * FROM c; DROP TABLE main.c; ALTER TABLE main.n RENAME TO c;
SELECT 'on_delete=' || coalesce(group_concat("from" || ':' || "to" || ':' || on_delete, ','), 'none') FROM pragma_foreign_key_list('c');
