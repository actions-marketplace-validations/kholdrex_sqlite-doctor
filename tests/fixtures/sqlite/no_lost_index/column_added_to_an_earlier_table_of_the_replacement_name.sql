-- sqlite3 prints: columns=id
CREATE TABLE users(id INTEGER PRIMARY KEY, email TEXT);
CREATE UNIQUE INDEX idx_users_email ON users(email);
CREATE TABLE __new_users(id INTEGER PRIMARY KEY);
ALTER TABLE __new_users ADD COLUMN email TEXT;
DROP TABLE __new_users;
CREATE TABLE __new_users(id INTEGER PRIMARY KEY);
INSERT INTO __new_users SELECT id FROM users;
DROP TABLE users;
ALTER TABLE __new_users RENAME TO users;
SELECT 'columns=' || group_concat(name) FROM pragma_table_info('users');
