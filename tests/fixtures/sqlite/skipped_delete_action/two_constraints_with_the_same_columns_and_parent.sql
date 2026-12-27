-- sqlite3 prints: on_delete=x:id:SET NULL,x:id:NO ACTION
CREATE TABLE p(id INTEGER PRIMARY KEY);
CREATE TABLE c(x,
 CONSTRAINT a FOREIGN KEY(x) REFERENCES p(id) ON UPDATE CASCADE,
 CONSTRAINT b FOREIGN KEY(x) REFERENCES p(id) ON DELETE CASCADE);
CREATE TABLE n(x,
 CONSTRAINT a FOREIGN KEY(x) REFERENCES p(id) ON UPDATE CASCADE,
 CONSTRAINT b FOREIGN KEY(x) REFERENCES p(id) ON DELETE SET NULL);
INSERT INTO n SELECT * FROM c; DROP TABLE c; ALTER TABLE n RENAME TO c;
SELECT 'on_delete=' || coalesce(group_concat("from" || ':' || "to" || ':' || on_delete, ','), 'none') FROM pragma_foreign_key_list('c');
