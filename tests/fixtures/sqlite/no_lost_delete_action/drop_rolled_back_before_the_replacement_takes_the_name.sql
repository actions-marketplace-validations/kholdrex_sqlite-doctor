-- sqlite3 prints: on_delete=x:id:CASCADE
CREATE TABLE p(id INTEGER PRIMARY KEY);
CREATE TABLE c(x REFERENCES p(id) ON DELETE CASCADE);
CREATE TABLE n(x REFERENCES p(id) ON DELETE CASCADE);
INSERT INTO n SELECT * FROM c;
BEGIN;
ALTER TABLE c RENAME COLUMN x TO k;
ALTER TABLE c ADD COLUMN x REFERENCES p(id) ON DELETE SET NULL;
DROP TABLE c;
ROLLBACK;
ALTER TABLE c RENAME TO bak;
ALTER TABLE n RENAME TO c;
DROP TABLE bak;
SELECT 'on_delete=' || coalesce(group_concat("from" || ':' || "to" || ':' || on_delete, ','), 'none') FROM pragma_foreign_key_list('c');
