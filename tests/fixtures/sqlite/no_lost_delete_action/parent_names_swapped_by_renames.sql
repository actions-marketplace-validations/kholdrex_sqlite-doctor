-- sqlite3 prints: on_delete=y:NO ACTION,x:CASCADE
PRAGMA legacy_alter_table=OFF;
CREATE TABLE p(id INTEGER PRIMARY KEY);
CREATE TABLE q(id INTEGER PRIMARY KEY);
CREATE TABLE c(x REFERENCES p(id) ON DELETE CASCADE, y REFERENCES q(id));
CREATE TABLE n(x REFERENCES p(id) ON DELETE CASCADE, y REFERENCES q(id));
ALTER TABLE q RENAME TO r;
ALTER TABLE p RENAME TO q;
INSERT INTO n SELECT * FROM c; DROP TABLE c; ALTER TABLE n RENAME TO c;
SELECT 'on_delete=' || coalesce(group_concat("from" || ':' || on_delete, ','), 'none') FROM pragma_foreign_key_list('c');
