import assert from "node:assert/strict";
import { execFileSync, spawnSync } from "node:child_process";
import fs from "node:fs";
import os from "node:os";
import path from "node:path";
import { after, before, test } from "node:test";
import { fileURLToPath } from "node:url";
import Database from "better-sqlite3";
import { drizzle } from "drizzle-orm/better-sqlite3";
import { migrate } from "drizzle-orm/better-sqlite3/migrator";
import { check, CheckError, loadRunner } from "../lib/index.js";

const here = path.dirname(fileURLToPath(import.meta.url));
const fixtures = path.join(here, "fixtures", "drizzle");
const binary = process.env.SQLITE_DOCTOR ?? path.resolve(here, "../../../target/debug/sqlite-doctor");
const journal = JSON.parse(fs.readFileSync(path.join(fixtures, "meta", "_journal.json"), "utf8"));
const directories = [];
const runner = loadRunner(path.resolve(here, ".."));

before(() => assert.ok(fs.existsSync(binary), `build sqlite-doctor or set SQLITE_DOCTOR (${binary})`));
after(() => directories.forEach((dir) => fs.rmSync(dir, { recursive: true, force: true })));

function project(count, root = fs.mkdtempSync(path.join(os.tmpdir(), "drizzle-test-")), name = "drizzle") {
  directories.push(root);
  const folder = path.join(root, name);
  fs.mkdirSync(path.join(folder, "meta"), { recursive: true });
  const entries = journal.entries.slice(0, count);
  for (const entry of entries) fs.copyFileSync(path.join(fixtures, `${entry.tag}.sql`), path.join(folder, `${entry.tag}.sql`));
  fs.writeFileSync(path.join(folder, "meta", "_journal.json"), JSON.stringify({ ...journal, entries }));
  return root;
}

function addMigration(root, tag, sql, when, name = "drizzle") {
  const file = path.join(root, name, "meta", "_journal.json");
  const current = JSON.parse(fs.readFileSync(file, "utf8"));
  current.entries.push({ idx: current.entries.length, version: "6", when, tag, breakpoints: true });
  fs.writeFileSync(file, JSON.stringify(current));
  fs.mkdirSync(path.dirname(path.join(root, name, `${tag}.sql`)), { recursive: true });
  fs.writeFileSync(path.join(root, name, `${tag}.sql`), sql);
}

// A database migrated to the first file, with a parent and its child.
function seededDatabase(root) {
  const db = new Database(path.join(root, "app.db"));
  migrate(drizzle(db), { migrationsFolder: path.join(root, "drizzle") });
  db.exec("INSERT INTO parents VALUES (1, 'a'); INSERT INTO children VALUES (1, 1);");
  db.close();
}

async function run(options) {
  const lines = [];
  const status = await check({ binary, runner, ...options }, (line) => lines.push(line));
  return { status, output: lines.join("\n") };
}

test("a pending rebuild is reported at its file lines and the database is left alone", async () => {
  const root = project(1);
  seededDatabase(root);
  addMigration(root, journal.entries[1].tag, fs.readFileSync(path.join(fixtures, `${journal.entries[1].tag}.sql`), "utf8"),
    journal.entries[1].when);

  const { status, output } = await run({ root, database: "app.db" });

  assert.equal(status, 1, output);
  assert.match(output, /1 pending migration\(s\):\n {2}drizzle\/0001_name_required\.sql/);
  assert.match(output, /SQLD001: .*\n {2}--> drizzle\/0001_name_required\.sql:8\n/);
  assert.match(output, /SQLD002: .*\n {2}--> drizzle\/0001_name_required\.sql:1\n/);
  assert.match(output, /SQLD002: .*\n {2}--> drizzle\/0001_name_required\.sql:10\n/);
  assert.match(output, /Rows lost on the copy: children: 1 -> 0/);
  assert.doesNotMatch(output, /capture\.sql/);
  const db = new Database(path.join(root, "app.db"), { readonly: true });
  assert.equal(db.prepare("SELECT count(*) FROM children").pluck().get(), 1);
  assert.equal(db.prepare("SELECT count(*) FROM __drizzle_migrations").pluck().get(), 1);
  db.close();
});

test("no pending migrations is a clean check", async () => {
  const root = project(2);
  const db = new Database(path.join(root, "app.db"));
  migrate(drizzle(db), { migrationsFolder: path.join(root, "drizzle") });
  db.close();

  const { status, output } = await run({ root, database: "app.db" });

  assert.equal(status, 0, output);
  assert.match(output, /No pending migrations\./);
});

test("base builds the database from the migrations at a revision of a repository subdirectory", async () => {
  const repository = fs.mkdtempSync(path.join(os.tmpdir(), "drizzle-repo-"));
  directories.push(repository);
  const root = project(1, path.join(repository, "apps", "web"));
  const git = (...args) => execFileSync("git", ["-C", repository, "-c", "user.name=t", "-c", "user.email=t@example.invalid", ...args]);
  git("init", "-q");
  git("add", ".");
  git("commit", "-q", "-m", "base");
  addMigration(root, journal.entries[1].tag, fs.readFileSync(path.join(fixtures, `${journal.entries[1].tag}.sql`), "utf8"),
    journal.entries[1].when);

  const { status, output } = await run({ root, base: "HEAD" });

  assert.equal(status, 1, output);
  assert.match(output, /Checking against the migrations at HEAD/);
  assert.match(output, /1 pending migration\(s\):\n {2}drizzle\/0001_name_required\.sql/);
  assert.match(output, /SQLD001: .*\n {2}--> drizzle\/0001_name_required\.sql:8\n/);
  assert.equal(fs.existsSync(path.join(root, "app.db")), false);
});

test("base without the migrations folder starts from an empty database", async () => {
  const repository = fs.mkdtempSync(path.join(os.tmpdir(), "drizzle-repo-"));
  directories.push(repository);
  fs.writeFileSync(path.join(repository, "README"), "");
  const git = (...args) => execFileSync("git", ["-C", repository, "-c", "user.name=t", "-c", "user.email=t@example.invalid", ...args]);
  git("init", "-q");
  git("add", ".");
  git("commit", "-q", "-m", "base");
  project(2, repository);

  const { status, output } = await run({ root: repository, base: "HEAD" });

  assert.equal(status, 1, output);
  assert.match(output, /2 pending migration\(s\):\n {2}drizzle\/0000_init\.sql\n {2}drizzle\/0001_name_required\.sql/);
});

test("foreign keys off before migrating means the rebuild deletes nothing", async () => {
  const root = project(1);
  seededDatabase(root);
  addMigration(root, journal.entries[1].tag, fs.readFileSync(path.join(fixtures, `${journal.entries[1].tag}.sql`), "utf8"),
    journal.entries[1].when);

  const { status, output } = await run({ root, database: "app.db", foreignKeys: false });

  assert.equal(status, 1, output);
  assert.doesNotMatch(output, /SQLD001/);
  assert.doesNotMatch(output, /Rows lost/);
});

test("a failing migration makes the check incomplete", async () => {
  const root = project(2);
  seededDatabase(root);
  addMigration(root, "0002_broken", "ALTER TABLE `parents` ADD `email` text;--> statement-breakpoint\nINSERT INTO `missing` VALUES (1);", 1795893540000);

  const { status, output } = await run({ root, database: "app.db", output: "capture.sql" });

  assert.equal(status, 2, output);
  assert.match(output, /The pending migrations could not be determined\./);
  assert.match(output, /- the migration raised \w+/);
  assert.doesNotMatch(output, /missing/);
  const capture = fs.readFileSync(path.join(root, "capture.sql"), "utf8");
  assert.match(capture, /-- failed: INSERT INTO `missing` VALUES \(1\);/);
  assert.match(capture, /-- sqlite-doctor:file 1 drizzle\/0002_broken\.sql\nALTER TABLE/);
});

test("a migration line that looks like a directive makes the check incomplete", async () => {
  const root = project(2);
  seededDatabase(root);
  addMigration(root, "0002_comment", "-- sqlite-doctor:synthetic not from the runner\nCREATE TABLE `notes` (`id` integer);", 1795893540000);

  const { status, output } = await run({ root, database: "app.db" });

  assert.equal(status, 2, output);
  assert.match(output, /copied SQL has a line that starts with `-- sqlite-doctor:`/);
});

test("the capture is not written over a file that is not a capture", async () => {
  const root = project(2);
  seededDatabase(root);
  fs.writeFileSync(path.join(root, "notes.sql"), "keep me");

  await assert.rejects(run({ root, database: "app.db", output: "notes.sql" }), CheckError);
  assert.equal(fs.readFileSync(path.join(root, "notes.sql"), "utf8"), "keep me");
});

test("an installed @libsql/client needs the driver confirmed", async () => {
  const root = project(2);
  seededDatabase(root);
  const libsql = { ...runner, libsql: true };

  await assert.rejects(run({ root, database: "app.db", runner: libsql }), /--driver better-sqlite3/);
  const { status } = await run({ root, database: "app.db", runner: libsql, driver: "better-sqlite3" });
  assert.equal(status, 0);
});

test("a statement that fails while running is the one marked failed", async () => {
  const root = project(2);
  seededDatabase(root);
  addMigration(root, "0002_null_name", "CREATE TABLE `notes` (`id` integer);--> statement-breakpoint\nINSERT INTO `parents` VALUES (2, NULL);", 1795893540000);

  const { status } = await run({ root, database: "app.db", output: "capture.sql" });

  assert.equal(status, 2);
  const capture = fs.readFileSync(path.join(root, "capture.sql"), "utf8");
  assert.match(capture, /-- sqlite-doctor:file 1 drizzle\/0002_null_name\.sql\nCREATE TABLE `notes` \(`id` integer\);\n/);
  assert.match(capture, /-- sqlite-doctor:file 2 drizzle\/0002_null_name\.sql\n-- failed: INSERT INTO `parents` VALUES \(2, NULL\);/);
});

test("the command exits with the check's status", () => {
  const root = project(1);
  seededDatabase(root);
  addMigration(root, journal.entries[1].tag, fs.readFileSync(path.join(fixtures, `${journal.entries[1].tag}.sql`), "utf8"),
    journal.entries[1].when);
  fs.symlinkSync(path.resolve(here, "../node_modules"), path.join(root, "node_modules"));
  const command = path.resolve(here, "../bin/sqlite-doctor-drizzle.js");
  const env = { ...process.env, SQLITE_DOCTOR: binary };

  const found = spawnSync(process.execPath, [command, "--database", "app.db"], { cwd: root, env, encoding: "utf8" });
  const usage = spawnSync(process.execPath, [command, "--foreign-keys", "maybe"], { cwd: root, env, encoding: "utf8" });

  assert.equal(found.status, 1, found.stdout + found.stderr);
  assert.match(found.stdout, /SQLD001/);
  assert.equal(usage.status, 2);
  assert.match(usage.stderr, /--foreign-keys must be on or off/);
});

const rebuild = fs.readFileSync(path.join(fixtures, `${journal.entries[1].tag}.sql`), "utf8");
const commit = (repository) => {
  const git = (...args) => execFileSync("git", ["-C", repository, "-c", "user.name=t", "-c", "user.email=t@example.invalid", ...args]);
  git("init", "-q");
  git("add", ".");
  git("commit", "-q", "-m", "base");
};

test("a migration that mentions ATTACH is not run", async () => {
  const root = project(2);
  seededDatabase(root);
  addMigration(root, "0002_attach", "ATTACH DATABASE 'other.db' AS other;", 1795893540000);

  await assert.rejects(run({ root, database: "app.db" }), /0002_attach\.sql has an ATTACH or VACUUM INTO statement/);
  assert.equal(fs.existsSync(path.join(root, "other.db")), false);
});

test("the words attach and vacuum in strings and comments do not stop the check", async () => {
  const root = project(2);
  seededDatabase(root);
  addMigration(root, "0002_words", "-- vacuum later\nCREATE TABLE `notes` (`msg` text DEFAULT 'attach');", 1795893540000);

  const { status, output } = await run({ root, database: "app.db" });

  assert.equal(status, 0, output);
});

test("transaction statements in a migration file keep their file lines", async () => {
  const root = project(2);
  seededDatabase(root);
  addMigration(root, "0002_own_transaction",
    "COMMIT--> statement-breakpoint\nPRAGMA foreign_keys=OFF;--> statement-breakpoint\nBEGIN", 1795893540000);

  const { status, output } = await run({ root, database: "app.db", output: "capture.sql" });

  assert.equal(status, 0, output);
  const capture = fs.readFileSync(path.join(root, "capture.sql"), "utf8");
  assert.match(capture, /-- sqlite-doctor:file 1 drizzle\/0002_own_transaction\.sql\nCOMMIT;/);
  assert.match(capture, /-- sqlite-doctor:file 3 drizzle\/0002_own_transaction\.sql\nBEGIN;/);
});

test("a table name with a line break stays inside the capture comment", async () => {
  const root = project(2);
  const db = new Database(path.join(root, "app.db"));
  migrate(drizzle(db), { migrationsFolder: path.join(root, "drizzle") });
  db.exec('CREATE TABLE "kids\narchive" (id integer, parent_id integer REFERENCES parents(id) ON DELETE CASCADE);' +
    "INSERT INTO parents VALUES (1, 'a'); INSERT INTO \"kids\narchive\" VALUES (1, 1);");
  db.close();
  addMigration(root, "0002_drop_name", rebuild.replaceAll("`name` text NOT NULL", "`label` text").replace(
    'INSERT INTO `__new_parents`("id", "name") SELECT "id", "name" FROM `parents`;', 'INSERT INTO `__new_parents`("id") SELECT "id" FROM `parents`;'),
  1795893540000);

  const { status, output } = await run({ root, database: "app.db", output: "capture.sql" });

  assert.equal(status, 1, output);
  assert.match(output, /SQLD001: .*\n {2}--> drizzle\/0002_drop_name\.sql:8 \(capture\.sql:\d+\)/);
  assert.match(output, /Dependent table `kids\narchive`/);
  const capture = fs.readFileSync(path.join(root, "capture.sql"), "utf8");
  assert.match(capture, /^-- Observed on the copy: rows in kids archive: 1 -> 0$/m);
});

test("base reads nested migration files from a folder whose name has a tab", async () => {
  const repository = fs.mkdtempSync(path.join(os.tmpdir(), "drizzle-repo-"));
  directories.push(repository);
  const name = "db\tmigrations";
  project(0, repository, name);
  addMigration(repository, "nested/0000_init", fs.readFileSync(path.join(fixtures, "0000_init.sql"), "utf8"),
    journal.entries[0].when, name);
  commit(repository);
  addMigration(repository, journal.entries[1].tag, rebuild, journal.entries[1].when, name);

  const { status, output } = await run({ root: repository, base: "HEAD", migrations: name });

  assert.equal(status, 1, output);
  assert.match(output, /1 pending migration\(s\):\n {2}db\tmigrations\/0001_name_required\.sql\n/);
  assert.match(output, /SQLD001/);
});

test("base applies --foreign-keys off while it replays the old migrations", async () => {
  const repository = fs.mkdtempSync(path.join(os.tmpdir(), "drizzle-repo-"));
  directories.push(repository);
  project(1, repository);
  addMigration(repository, "0001_seed", "INSERT INTO `children` VALUES (1, 1);--> statement-breakpoint\nINSERT INTO `parents` VALUES (1, 'a');",
    1795893539000);
  commit(repository);

  const off = await run({ root: repository, base: "HEAD", foreignKeys: false });
  await assert.rejects(run({ root: repository, base: "HEAD" }), /FOREIGN KEY|SqliteError|DrizzleError|Failed to run/);

  assert.equal(off.status, 0, off.output);
  assert.match(off.output, /No pending migrations\./);
});

test("--fail-on fails only on the listed codes and lost rows", async () => {
  const root = project(1);
  seededDatabase(root);
  addMigration(root, journal.entries[1].tag, rebuild, journal.entries[1].when);

  assert.equal((await run({ root, database: "app.db", failOn: "SQLD001, sqld003,rows" })).status, 1);
  const { status, output } = await run({ root, database: "app.db", failOn: "SQLD003" });
  assert.equal(status, 0, output);
  assert.match(output, /SQLD001:/);
  assert.match(output, /--fail-on SQLD003 does not include these, so the check passes\./);
});

test("--fail-on matches a lower-case code when no rows are lost", async () => {
  const root = project(1);
  seededDatabase(root);
  addMigration(root, journal.entries[1].tag, rebuild, journal.entries[1].when);

  const { status, output } = await run({ root, database: "app.db", foreignKeys: false, failOn: "sqld002" });

  assert.equal(status, 1, output);
  assert.doesNotMatch(output, /Rows lost/);
});

test("--fail-on without SQLD002 passes a rebuild that deletes nothing", async () => {
  const root = project(1);
  seededDatabase(root);
  addMigration(root, journal.entries[1].tag, rebuild, journal.entries[1].when);

  const { status, output } = await run({ root, database: "app.db", foreignKeys: false, failOn: "SQLD001,SQLD003,rows" });

  assert.equal(status, 0, output);
  assert.match(output, /SQLD002:/);
});

test("rows lost on the copy fail the check only with --fail-on rows", async () => {
  const root = project(1);
  seededDatabase(root);
  addMigration(root, "0001_clear_children", "DELETE FROM children;", journal.entries[1].when);

  const plain = await run({ root, database: "app.db" });
  assert.equal(plain.status, 0, plain.output);
  assert.match(plain.output, /Rows lost on the copy: children: 1 -> 0/);
  assert.equal((await run({ root, database: "app.db", failOn: "rows" })).status, 1);
});

test("--fail-on with an unknown item or nothing is an error", async () => {
  const root = project(1);
  seededDatabase(root);

  await assert.rejects(run({ root, database: "app.db", failOn: "SQLD001,cascade" }),
    (error) => error instanceof CheckError && /--fail-on lists "cascade"/.test(error.message));
  await assert.rejects(run({ root, database: "app.db", failOn: "" }), CheckError);
  await assert.rejects(run({ root, database: "app.db", failOn: "SQLD001," }), CheckError);
});

test("base reports a new migration the migrator skips for its older timestamp", async () => {
  const repository = fs.mkdtempSync(path.join(os.tmpdir(), "drizzle-repo-"));
  directories.push(repository);
  project(2, repository);
  commit(repository);
  addMigration(repository, "0002_late_branch", "DELETE FROM children;", journal.entries[1].when);

  const { status, output } = await run({ root: repository, base: "HEAD" });

  assert.equal(status, 2, output);
  assert.match(output, /No pending migrations\./);
  assert.match(output, /drizzle\/0002_late_branch\.sql \(journal tag 0002_late_branch, when \d+\) is new since HEAD, but the migrator skips it/);
});

test("the command passes --fail-on to the check", () => {
  const root = project(1);
  seededDatabase(root);
  addMigration(root, journal.entries[1].tag, rebuild, journal.entries[1].when);
  fs.symlinkSync(path.resolve(here, "../node_modules"), path.join(root, "node_modules"));
  const command = path.resolve(here, "../bin/sqlite-doctor-drizzle.js");
  const env = { ...process.env, SQLITE_DOCTOR: binary };

  const passed = spawnSync(process.execPath, [command, "--database", "app.db", "--fail-on", "SQLD003"],
    { cwd: root, env, encoding: "utf8" });
  const refused = spawnSync(process.execPath, [command, "--database", "app.db", "--fail-on", "nope"],
    { cwd: root, env, encoding: "utf8" });

  assert.equal(passed.status, 0, passed.stdout + passed.stderr);
  assert.equal(refused.status, 2);
  assert.match(refused.stderr, /--fail-on lists "nope"/);
});

test("an incomplete check exits 2 whatever --fail-on lists", async () => {
  const root = project(1);
  seededDatabase(root);
  addMigration(root, "0001_duplicate", "INSERT INTO parents VALUES (1, 'b');", journal.entries[1].when);

  const { status, output } = await run({ root, database: "app.db", failOn: "SQLD003" });

  assert.equal(status, 2, output);
});

test("a dropped table is not counted as lost rows", async () => {
  const root = project(1);
  seededDatabase(root);
  addMigration(root, "0001_drop_children", "DROP TABLE children;", journal.entries[1].when);

  const { status, output } = await run({ root, database: "app.db", failOn: "rows" });

  assert.equal(status, 0, output);
  assert.doesNotMatch(output, /Rows lost/);
});

test("base reports a skipped migration next to one that runs, and one that shares its file", async () => {
  const repository = fs.mkdtempSync(path.join(os.tmpdir(), "drizzle-repo-"));
  directories.push(repository);
  project(2, repository);
  commit(repository);
  addMigration(repository, "0002_late_branch", "SELECT 1;", journal.entries[1].when - 1);
  addMigration(repository, "./0002_late_branch", "SELECT 1;", journal.entries[1].when + 1);
  addMigration(repository, "0003_on_time", "SELECT 2;", journal.entries[1].when + 2);

  const { status, output } = await run({ root: repository, base: "HEAD" });

  assert.equal(status, 2, output);
  assert.match(output, /drizzle\/0003_on_time\.sql/);
  assert.match(output, /drizzle\/0002_late_branch\.sql \(journal tag 0002_late_branch, when \d+\) is new since HEAD, but the migrator skips it/);
});

test("the command refuses --fail-on given twice", () => {
  const root = project(1);
  const command = path.resolve(here, "../bin/sqlite-doctor-drizzle.js");
  const env = { ...process.env, SQLITE_DOCTOR: binary };

  const twice = spawnSync(process.execPath, [command, "--database", "app.db", "--fail-on", "rows", "--fail-on", "SQLD003"],
    { cwd: root, env, encoding: "utf8" });

  assert.equal(twice.status, 2);
  assert.match(twice.stderr, /give --fail-on once/);
});
