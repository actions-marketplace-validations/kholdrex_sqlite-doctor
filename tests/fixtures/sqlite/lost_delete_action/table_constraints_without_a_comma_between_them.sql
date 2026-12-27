-- sqlite3 prints: on_delete=b:id:NO ACTION,a:id:NO ACTION
CREATE TABLE p(id INTEGER PRIMARY KEY);
CREATE TABLE c(a, b REFERENCES p(id) ON DELETE CASCADE);
CREATE TABLE n(a, b, FOREIGN KEY(a) REFERENCES p(id) FOREIGN KEY(b) REFERENCES p(id));
INSERT INTO n SELECT * FROM c;
DROP TABLE c;
ALTER TABLE n RENAME TO c;
SELECT 'on_delete=' || coalesce(group_concat("from" || ':' || "to" || ':' || on_delete, ','), 'none') FROM pragma_foreign_key_list('c');
