-- sqlite3 prints: on_delete=CASCADE
CREATE TABLE tenants(id INTEGER PRIMARY KEY);
CREATE TABLE parents(id INTEGER PRIMARY KEY, tenant_id INTEGER REFERENCES tenants(id) ON DELETE CASCADE, name TEXT);
CREATE TABLE __new_parents(id INTEGER PRIMARY KEY, tenant_id INTEGER REFERENCES tenants(id) ON DELETE CASCADE, name TEXT NOT NULL DEFAULT '');
INSERT INTO __new_parents SELECT * FROM parents;
DROP TABLE parents;
ALTER TABLE __new_parents RENAME TO parents;
SELECT 'on_delete=' || on_delete FROM pragma_foreign_key_list('parents');
