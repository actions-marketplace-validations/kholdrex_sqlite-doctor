-- sqlite3 prints: on_delete=CASCADE
CREATE TABLE tenants(id INTEGER PRIMARY KEY);
CREATE TABLE parents(id INTEGER PRIMARY KEY, tenant_id INTEGER REFERENCES tenants(id) ON DELETE CASCADE, name TEXT);
CREATE TABLE notes(id INTEGER PRIMARY KEY, tenant_id INTEGER REFERENCES tenants(id), body TEXT);
CREATE TABLE __new_notes(id INTEGER PRIMARY KEY, tenant_id INTEGER REFERENCES tenants(id), body TEXT NOT NULL DEFAULT '');
INSERT INTO __new_notes SELECT * FROM notes;
DROP TABLE notes;
ALTER TABLE __new_notes RENAME TO notes;
SELECT 'on_delete=' || on_delete FROM pragma_foreign_key_list('parents');
