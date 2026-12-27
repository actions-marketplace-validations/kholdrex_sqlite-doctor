-- sqlite3 prints: columns=id
CREATE TABLE users(id INTEGER PRIMARY KEY);
ALTER TABLE users ADD COLUMN email TEXT;
CREATE UNIQUE INDEX idx_users_email ON users(email);
ALTER TABLE users RENAME TO old_users;
CREATE TABLE users(id INTEGER PRIMARY KEY);
INSERT INTO users SELECT id FROM old_users;
DROP TABLE old_users;
SELECT 'columns=' || group_concat(name) FROM pragma_table_info('users');
