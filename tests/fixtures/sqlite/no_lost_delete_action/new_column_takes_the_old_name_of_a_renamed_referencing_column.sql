-- sqlite3 prints: on_delete=x:id:NO ACTION,y:id:CASCADE
CREATE TABLE p(id INTEGER PRIMARY KEY);
CREATE TABLE c(x REFERENCES p(id) ON DELETE CASCADE);
ALTER TABLE c RENAME COLUMN x TO y;
ALTER TABLE c ADD COLUMN x REFERENCES p(id);
CREATE TABLE n(y REFERENCES p(id) ON DELETE CASCADE, x REFERENCES p(id));
INSERT INTO n SELECT * FROM c;
DROP TABLE c;
ALTER TABLE n RENAME TO c;
SELECT 'on_delete=' || coalesce(group_concat("from" || ':' || "to" || ':' || on_delete, ','), 'none') FROM pragma_foreign_key_list('c');
