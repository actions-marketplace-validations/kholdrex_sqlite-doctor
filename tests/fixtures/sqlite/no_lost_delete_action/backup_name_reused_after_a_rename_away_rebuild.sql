-- sqlite3 prints: on_delete=x:id:CASCADE
CREATE TABLE p(id INTEGER PRIMARY KEY);
CREATE TABLE c(x REFERENCES p(id) ON DELETE CASCADE);
ALTER TABLE c RENAME TO old;
CREATE TABLE c(x REFERENCES p(id) ON DELETE CASCADE);
INSERT INTO c SELECT * FROM old; DROP TABLE old;
CREATE TABLE old(x REFERENCES p(id) ON DELETE SET NULL);
DROP TABLE old;
SELECT 'on_delete=' || coalesce(group_concat("from" || ':' || "to" || ':' || on_delete, ','), 'none') FROM pragma_foreign_key_list('c');
