import assert from "node:assert/strict";
import { readFileSync } from "node:fs";

const src = readFileSync(new URL("./Certificates.lean", import.meta.url), "utf8");
const families = JSON.parse(src.split(":=")[1].split("end Golomb")[0].trim());
const placements = new Set();
function isRuler(row) {
  const seen = new Uint8Array(64);
  for (let i = 1; i < row.length; i++) {
    for (let j = 0; j < i; j++) {
      const d = Math.abs(row[i] - row[j]);
      if (!d || seen[d]) return false;
      seen[d] = 1;
    }
  }
  return true;
}
const board = Array.from({ length: 64 }, (_, i) => i);
for (const base of families) {
  for (let t = 0; t + Math.max(...base[0]) < 64; t++) {
    for (const reflect of [false, true]) {
      const f = base.map(row => row.map(x => {
        const y = (x + t) % 64;
        return reflect ? 63 - y : y;
      }));
      assert.equal(f.length, 8);
      assert.deepEqual(f.flat().sort((a, b) => a - b), board);
      for (const r of f) assert.ok(r.length === 8 && isRuler(r));
      placements.add(f[0].sort((a, b) => a - b).join(","));
    }
  }
}

// Independently try all C(36,7) normalized eight-point subsets, without pruning.
const counts = new Map();
let tested = 0;
function enumerate(row, next) {
  if (row.length === 8) {
    tested++;
    if (isRuler(row)) {
      const span = row[7];
      counts.set(span, (counts.get(span) ?? 0) + 1);
      for (let t = 0; t + span < 64; t++) {
        assert.ok(placements.delete(row.map(x => x + t).join(",")), "missing " + row + " at " + t);
      }
    }
    return;
  }
  for (let x = next; x <= 36 - (7 - row.length); x++) {
    row.push(x);
    enumerate(row, x + 1);
    row.pop();
  }
}
const total = placements.size;
enumerate([0], 1);
assert.equal(placements.size, 0);
console.log({ tested, normalizedBySpan: Object.fromEntries(counts), placements: total, bases: families.length });
