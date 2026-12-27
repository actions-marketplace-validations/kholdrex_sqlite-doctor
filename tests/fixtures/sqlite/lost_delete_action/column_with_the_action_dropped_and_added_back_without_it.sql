-- sqlite3 prints: on_delete=x:NO ACTION
CREATE TABLE p(id INTEGER PRIMARY KEY);
CREATE TABLE c(x REFERENCES p(id) ON DELETE CASCADE);
CREATE TABLE n(k,x REFERENCES p(id) ON DELETE CASCADE);
ALTER TABLE n DROP COLUMN x;
ALTER TABLE n ADD COLUMN x REFERENCES p(id);
ALTER TABLE n DROP COLUMN k;
INSERT INTO n SELECT * FROM c; DROP TABLE c; ALTER TABLE n RENAME TO c;
SELECT 'on_delete=' || coalesce(group_concat("from" || ':' || on_delete, ','), 'none') FROM pragma_foreign_key_list('c');
