-- sqlite3 prints: before=1 after=0
PRAGMA foreign_keys=ON;
CREATE TABLE parents(id INTEGER PRIMARY KEY);
CREATE TABLE children(parent_id REFERENCES parents(id) ON DELETE CASCADE, note TEXT);
INSERT INTO parents VALUES(1);
INSERT INTO children VALUES(1, 'a');
ATTACH ':memory:' AS aux;
ALTER TABLE children RENAME TO kept_children;
CREATE TABLE children(parent_id, note);
ALTER TABLE children RENAME COLUMN parent_id TO k;
ALTER TABLE children DROP COLUMN k;
CREATE TABLE __new_parents(id INTEGER PRIMARY KEY);
INSERT INTO __new_parents SELECT * FROM parents;
SELECT 'before=' || count(*) FROM kept_children;
DROP TABLE parents;
ALTER TABLE __new_parents RENAME TO parents;
SELECT 'after=' || count(*) FROM kept_children;
