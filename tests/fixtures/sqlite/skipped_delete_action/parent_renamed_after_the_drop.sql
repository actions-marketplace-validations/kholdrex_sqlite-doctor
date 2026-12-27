-- sqlite3 prints: on_delete=x:id:NO ACTION
PRAGMA legacy_alter_table=OFF;
CREATE TABLE p(id INTEGER PRIMARY KEY);
CREATE TABLE c(x REFERENCES p(id) ON DELETE CASCADE);
CREATE TABLE n(x REFERENCES p(id));
INSERT INTO n SELECT * FROM c;
DROP TABLE c;
ALTER TABLE p RENAME TO q;
ALTER TABLE n RENAME TO c;
SELECT 'on_delete=' || coalesce(group_concat("from" || ':' || "to" || ':' || on_delete, ','), 'none') FROM pragma_foreign_key_list('c');
