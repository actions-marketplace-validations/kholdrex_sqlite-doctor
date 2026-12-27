-- sqlite3 prints: columns=id
CREATE TABLE users(id INTEGER PRIMARY KEY, email TEXT);
CREATE UNIQUE INDEX idx_users_email ON users(email);
CREATE TABLE __new_users(id INTEGER PRIMARY KEY);
CREATE TEMP TABLE __new_users(z);
ALTER TABLE temp.__new_users ADD COLUMN email TEXT;
DROP TABLE temp.__new_users;
INSERT INTO __new_users SELECT id FROM users;
DROP TABLE users;
ALTER TABLE __new_users RENAME TO users;
SELECT 'columns=' || group_concat(name) FROM pragma_table_info('users');
