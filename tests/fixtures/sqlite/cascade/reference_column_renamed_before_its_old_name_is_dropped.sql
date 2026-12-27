-- sqlite3 prints: before=1 after=0
PRAGMA foreign_keys=ON;
CREATE TABLE parents(id INTEGER PRIMARY KEY);
CREATE TABLE children(parent_id REFERENCES parents(id) ON DELETE CASCADE, note TEXT);
INSERT INTO parents VALUES(1);
INSERT INTO children VALUES(1, 'a');
ALTER TABLE children RENAME COLUMN parent_id TO parent;
ALTER TABLE children ADD COLUMN parent_id;
ALTER TABLE children DROP COLUMN parent_id;
CREATE TABLE __new_parents(id INTEGER PRIMARY KEY);
INSERT INTO __new_parents SELECT * FROM parents;
SELECT 'before=' || count(*) FROM children;
DROP TABLE parents;
ALTER TABLE __new_parents RENAME TO parents;
SELECT 'after=' || count(*) FROM children;
