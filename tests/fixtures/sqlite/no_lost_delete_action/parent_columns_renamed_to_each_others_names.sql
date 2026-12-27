-- sqlite3 prints: on_delete=x:id:NO ACTION,x:pk:CASCADE
CREATE TABLE p(id INTEGER PRIMARY KEY, code INTEGER UNIQUE);
CREATE TABLE c(x REFERENCES p(id) ON DELETE CASCADE REFERENCES p(code));
ALTER TABLE p RENAME COLUMN id TO pk;
ALTER TABLE p RENAME COLUMN code TO id;
CREATE TABLE n(x REFERENCES p(pk) ON DELETE CASCADE REFERENCES p(id));
INSERT INTO n SELECT * FROM c;
DROP TABLE c;
ALTER TABLE n RENAME TO c;
SELECT 'on_delete=' || coalesce(group_concat("from" || ':' || "to" || ':' || on_delete, ','), 'none') FROM pragma_foreign_key_list('c');
