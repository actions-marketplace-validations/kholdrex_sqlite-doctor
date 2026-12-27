-- sqlite3 prints: on_delete=x:id:NO ACTION,x:pk:CASCADE
PRAGMA legacy_alter_table=OFF;
CREATE TABLE p(id INTEGER PRIMARY KEY, code INTEGER UNIQUE);
CREATE TABLE c(x REFERENCES p(id) ON DELETE CASCADE REFERENCES p(code));
ALTER TABLE p RENAME COLUMN id TO pk;
ALTER TABLE p RENAME COLUMN code TO id;
ALTER TABLE p RENAME TO q;
CREATE TABLE n(x REFERENCES q(pk) ON DELETE CASCADE REFERENCES q(id));
INSERT INTO n SELECT * FROM c; DROP TABLE c; ALTER TABLE n RENAME TO c;
SELECT 'on_delete=' || coalesce(group_concat("from" || ':' || "to" || ':' || on_delete, ','), 'none') FROM pragma_foreign_key_list('c');
