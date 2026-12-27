-- sqlite3 prints: on_delete=NO ACTION
CREATE TABLE tenants(id INTEGER PRIMARY KEY);
CREATE TABLE parents(id INTEGER PRIMARY KEY, tenant_id INTEGER REFERENCES tenants(id) ON DELETE CASCADE, name TEXT);
CREATE TEMPORARY TABLE __temp__parents AS SELECT id, tenant_id, name FROM parents;
DROP TABLE parents;
CREATE TABLE parents(id INTEGER PRIMARY KEY, tenant_id INTEGER, name TEXT NOT NULL DEFAULT '', FOREIGN KEY (tenant_id) REFERENCES tenants (id));
INSERT INTO parents (id, tenant_id, name) SELECT id, tenant_id, name FROM __temp__parents;
DROP TABLE __temp__parents;
SELECT 'on_delete=' || on_delete FROM pragma_foreign_key_list('parents');
