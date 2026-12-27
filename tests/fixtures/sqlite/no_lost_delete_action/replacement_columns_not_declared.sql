-- sqlite3 prints: foreign_keys=0
CREATE TABLE tenants(id INTEGER PRIMARY KEY);
CREATE TABLE parents(id INTEGER PRIMARY KEY, tenant_id INTEGER REFERENCES tenants(id) ON DELETE CASCADE, name TEXT);
CREATE TABLE __new_parents AS SELECT * FROM parents;
DROP TABLE parents;
ALTER TABLE __new_parents RENAME TO parents;
SELECT 'foreign_keys=' || count(*) FROM pragma_foreign_key_list('parents');
