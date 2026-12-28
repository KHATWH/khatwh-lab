// How many orders does a copied SQLite file miss, depending on when you copy it? (WAL mode, default settings, app running)
import { DatabaseSync } from "node:sqlite";
import { copyFileSync, mkdtempSync, rmSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
const dir = mkdtempSync(join(tmpdir(), "sweep-")), f = join(dir, "shop.db"), c = join(dir, "c.db");
const live = new DatabaseSync(f);
live.exec("PRAGMA journal_mode = WAL; CREATE TABLE orders (id INTEGER PRIMARY KEY, customer TEXT, total REAL)");
const add = live.prepare("INSERT INTO orders (customer, total) VALUES (?, ?)");
const rows = []; let askedComplete = 0;
for (let i = 1; i <= 5000; i++) {
  add.run(`customer ${i}`, i * 10);
  if (i % 10) continue;
  copyFileSync(f, c);
  const db = new DatabaseSync(c);
  let got, integrity;
  try { integrity = db.prepare("PRAGMA integrity_check").get().integrity_check; got = db.prepare("SELECT count(*) n FROM orders").get().n; } catch (e) { got = e.message; }
  db.close();
  rows.push([i, got, integrity]);
  rmSync(c, { force: true }); live.exec(`VACUUM INTO '${c.replaceAll("\\","/")}'`);
  const good = new DatabaseSync(c); if (good.prepare("SELECT count(*) n FROM orders").get().n === i) askedComplete++; good.close(); rmSync(c, { force: true });
}
console.log("VACUUM INTO complete:", askedComplete, "of", rows.length, "| copies with no orders table:", rows.filter((r) => typeof r[1] !== "number").length);
live.close(); rmSync(dir, { recursive: true });
const num = rows.filter((r) => typeof r[1] === "number"), miss = num.map((r) => r[0] - r[1]);
console.log("no table at all:", rows.filter((r) => typeof r[1] !== "number").map((r) => r.join("|")).slice(-2));
console.log("copies", rows.length, "complete", miss.filter((m) => m === 0).length, "max missing", Math.max(...miss), "avg", miss.reduce((a, b) => a + b, 0) / miss.length);
console.log("integrity not ok:", rows.filter((r) => r[2] !== "ok").length);
console.log(rows.filter((r) => r[0] % 500 === 0).map((r) => r.join("→")).join("  "));
