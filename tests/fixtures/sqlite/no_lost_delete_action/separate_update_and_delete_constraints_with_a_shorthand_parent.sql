-- sqlite3 prints: on_delete=user_id:<PK>:CASCADE,user_id:id:NO ACTION
CREATE TABLE users(id INTEGER PRIMARY KEY);
CREATE TABLE tasks(id INTEGER PRIMARY KEY, user_id INTEGER,
  CONSTRAINT fk_update FOREIGN KEY(user_id) REFERENCES users(id) ON UPDATE CASCADE,
  CONSTRAINT fk_delete FOREIGN KEY(user_id) REFERENCES users(id) ON DELETE CASCADE
);
CREATE TABLE new_tasks(id INTEGER PRIMARY KEY, user_id INTEGER,
  CONSTRAINT fk_update FOREIGN KEY(user_id) REFERENCES users(id) ON UPDATE CASCADE,
  CONSTRAINT fk_delete FOREIGN KEY(user_id) REFERENCES users ON DELETE CASCADE
);
INSERT INTO new_tasks SELECT * FROM tasks;
DROP TABLE tasks;
ALTER TABLE new_tasks RENAME TO tasks;
SELECT 'on_delete=' || coalesce(group_concat("from" || ':' || coalesce("to", '<PK>') || ':' || on_delete, ','), 'none') FROM pragma_foreign_key_list('tasks');
