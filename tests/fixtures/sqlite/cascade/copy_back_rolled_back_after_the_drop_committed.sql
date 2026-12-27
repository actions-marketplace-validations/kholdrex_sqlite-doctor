-- sqlite3 prints: before=1 after=0
PRAGMA foreign_keys=ON;
CREATE TABLE parents(id INTEGER PRIMARY KEY);
CREATE TABLE children(parent_id REFERENCES parents(id) ON DELETE CASCADE, note TEXT);
INSERT INTO parents VALUES(1);
INSERT INTO children VALUES(1, 'a');
CREATE TABLE holding AS SELECT * FROM parents;
SELECT 'before=' || count(*) FROM children;
DROP TABLE parents;
SAVEPOINT s;
CREATE TABLE parents AS SELECT * FROM holding;
ROLLBACK TO s;
RELEASE s;
SELECT 'after=' || count(*) FROM children;
