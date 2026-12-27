-- sqlite3 prints: on_delete=NO ACTION
CREATE TABLE tenants(id INTEGER PRIMARY KEY);
CREATE TABLE parents(id INTEGER PRIMARY KEY, tenant_id INTEGER REFERENCES tenants(id) ON DELETE CASCADE, name TEXT);
ALTER TABLE parents RENAME TO old_parents;
CREATE TABLE parents(id INTEGER PRIMARY KEY, tenant_id INTEGER REFERENCES tenants(id), name TEXT);
INSERT INTO parents SELECT * FROM old_parents;
DROP TABLE old_parents;
SELECT 'on_delete=' || on_delete FROM pragma_foreign_key_list('parents');
