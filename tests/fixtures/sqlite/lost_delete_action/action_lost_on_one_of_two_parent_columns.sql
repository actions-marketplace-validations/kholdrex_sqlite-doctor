-- sqlite3 prints: on_delete=x:code:NO ACTION,x:id:CASCADE
CREATE TABLE p(id INTEGER PRIMARY KEY, code INTEGER UNIQUE);
CREATE TABLE c(x, FOREIGN KEY(x) REFERENCES p(id) ON DELETE CASCADE, FOREIGN KEY(x) REFERENCES p(code) ON DELETE CASCADE);
CREATE TABLE n(x, FOREIGN KEY(x) REFERENCES p(id) ON DELETE CASCADE, FOREIGN KEY(x) REFERENCES p(code));
INSERT INTO n SELECT * FROM c;
DROP TABLE c;
ALTER TABLE n RENAME TO c;
SELECT 'on_delete=' || coalesce(group_concat("from" || ':' || "to" || ':' || on_delete, ','), 'none') FROM pragma_foreign_key_list('c');
