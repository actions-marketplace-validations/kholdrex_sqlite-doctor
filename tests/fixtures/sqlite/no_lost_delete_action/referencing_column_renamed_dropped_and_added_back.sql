-- sqlite3 prints: on_delete=y:id:CASCADE
CREATE TABLE p(id INTEGER PRIMARY KEY);
CREATE TABLE c(k, x REFERENCES p(id) ON DELETE SET NULL);
ALTER TABLE c RENAME COLUMN x TO y;
ALTER TABLE c DROP COLUMN y;
ALTER TABLE c ADD COLUMN y REFERENCES p(id) ON DELETE CASCADE;
CREATE TABLE n(k, y REFERENCES p(id) ON DELETE CASCADE);
INSERT INTO n SELECT * FROM c;
DROP TABLE c;
ALTER TABLE n RENAME TO c;
SELECT 'on_delete=' || coalesce(group_concat("from" || ':' || "to" || ':' || on_delete, ','), 'none') FROM pragma_foreign_key_list('c');
