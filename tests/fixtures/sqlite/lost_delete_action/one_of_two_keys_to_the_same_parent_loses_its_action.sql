-- sqlite3 prints: on_delete=b:NO ACTION,a:SET NULL
CREATE TABLE p(id INTEGER PRIMARY KEY);
CREATE TABLE c(a REFERENCES p(id) ON DELETE SET NULL, b REFERENCES p(id) ON DELETE CASCADE);
CREATE TABLE n(a,b, FOREIGN KEY(a) REFERENCES p(id) ON DELETE SET NULL, FOREIGN KEY(b) REFERENCES p(id));
INSERT INTO n SELECT * FROM c; DROP TABLE c; ALTER TABLE n RENAME TO c;
SELECT 'on_delete=' || coalesce(group_concat("from" || ':' || on_delete, ','), 'none') FROM pragma_foreign_key_list('c');
