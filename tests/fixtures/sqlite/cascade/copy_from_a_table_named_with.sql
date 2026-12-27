-- sqlite3 prints: before=1 after=0
PRAGMA foreign_keys=ON;
CREATE TABLE with(id INTEGER PRIMARY KEY);
CREATE TABLE children(parent_id REFERENCES with(id) ON DELETE CASCADE, note TEXT);
INSERT INTO with VALUES(1);
INSERT INTO children VALUES(1, 'a');
CREATE TABLE __new_with(id INTEGER PRIMARY KEY);
INSERT INTO __new_with SELECT * FROM with;
SELECT 'before=' || count(*) FROM children;
DROP TABLE with;
ALTER TABLE __new_with RENAME TO with;
SELECT 'after=' || count(*) FROM children;
