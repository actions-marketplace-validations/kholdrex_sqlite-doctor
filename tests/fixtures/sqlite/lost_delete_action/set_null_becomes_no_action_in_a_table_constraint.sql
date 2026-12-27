-- sqlite3 prints: on_delete=NO ACTION
CREATE TABLE tenants(id INTEGER PRIMARY KEY);
CREATE TABLE parents(id INTEGER PRIMARY KEY, tenant_id INTEGER, name TEXT, CONSTRAINT fk_tenant FOREIGN KEY (tenant_id) REFERENCES tenants (id) ON DELETE SET NULL);
CREATE TABLE __new_parents(id INTEGER PRIMARY KEY, tenant_id INTEGER, name TEXT NOT NULL DEFAULT '', CONSTRAINT fk_tenant FOREIGN KEY (tenant_id) REFERENCES tenants (id));
INSERT INTO __new_parents SELECT * FROM parents;
DROP TABLE parents;
ALTER TABLE __new_parents RENAME TO parents;
SELECT 'on_delete=' || on_delete FROM pragma_foreign_key_list('parents');
