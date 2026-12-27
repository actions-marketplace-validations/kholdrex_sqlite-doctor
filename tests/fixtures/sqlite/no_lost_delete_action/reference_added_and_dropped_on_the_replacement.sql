-- sqlite3 prints: on_delete=none
CREATE TABLE p(id INTEGER PRIMARY KEY);
CREATE TABLE c(x REFERENCES p(id) ON DELETE CASCADE);
CREATE TABLE n(x);
ALTER TABLE n ADD COLUMN y REFERENCES p(id);
ALTER TABLE n DROP COLUMN y;
INSERT INTO n SELECT * FROM c; DROP TABLE c; ALTER TABLE n RENAME TO c;
SELECT 'on_delete=' || coalesce(group_concat("from" || ':' || on_delete, ','), 'none') FROM pragma_foreign_key_list('c');
