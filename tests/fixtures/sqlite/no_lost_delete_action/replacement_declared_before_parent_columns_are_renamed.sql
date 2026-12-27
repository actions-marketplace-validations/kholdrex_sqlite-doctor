-- sqlite3 prints: on_delete=x:id:CASCADE,x:pk:SET NULL
CREATE TABLE p(id INTEGER PRIMARY KEY, code INTEGER UNIQUE);
CREATE TABLE c(k);
CREATE TABLE n(k, x REFERENCES p(id) ON DELETE SET NULL REFERENCES p(code) ON DELETE CASCADE);
ALTER TABLE p RENAME COLUMN id TO pk;
ALTER TABLE p RENAME COLUMN code TO id;
ALTER TABLE c ADD COLUMN x REFERENCES p(pk) ON DELETE SET NULL REFERENCES p(id) ON DELETE CASCADE;
INSERT INTO n SELECT * FROM c; DROP TABLE c; ALTER TABLE n RENAME TO c;
SELECT 'on_delete=' || coalesce(group_concat("from" || ':' || "to" || ':' || on_delete, ','), 'none') FROM pragma_foreign_key_list('c');
