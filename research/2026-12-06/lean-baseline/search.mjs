/**
 * Find a partition that works for every legal translation of the first row.
 * A cut of the 64-cycle at a different origin can change a distance d into 64-d.
 */
export function findPartition(seed) {
  const lastShift = 63 - seed.at(-1);
  const allShifts = 2 ** (lastShift + 1) - 1;
  const reserved = new Set(seed);
  const pairs = Array.from({ length: 64 }, () => []);

  for (let x = 0; x < 64; x++) {
    for (let y = 0; y < x; y++) {
      const distance = Math.min(x - y, 64 - x + y);
      let shortAt = 0;
      for (let shift = 0; shift <= lastShift; shift++) {
        const actual = Math.abs((x + shift) % 64 - (y + shift) % 64);
        if (actual === distance) shortAt |= 1 << shift;
      }
      pairs[x][y] = [distance, shortAt];
    }
  }

  const candidates = [];
  // -1 means unused, -2 means used twice at complementary cuts.
  const state = new Int32Array(33).fill(-1);
  function extend(row, next) {
    if (row.length === 8) {
      const bits = row.reduce((mask, x) => mask | (1n << BigInt(x)), 0n);
      candidates.push({ row: row.slice(), lo: Number(bits & 0xffffffffn), hi: Number(bits >> 32n) });
      return;
    }
    for (let x = next; x <= 64 - (8 - row.length); x++) {
      if (reserved.has(x)) continue;
      const undo = [];
      for (const y of row) {
        const [distance, shortAt] = pairs[x][y];
        const old = state[distance];
        if (old !== -1 && (old === -2 || (old ^ shortAt) !== allShifts)) break;
        undo.push([distance, old]);
        state[distance] = old === -1 ? shortAt : -2;
      }
      if (undo.length === row.length) {
        row.push(x);
        extend(row, x + 1);
        row.pop();
      }
      for (let i = undo.length - 1; i >= 0; i--) {
        const [distance, old] = undo[i];
        state[distance] = old;
      }
    }
  }

  extend([], 0);
  const points = Array.from({ length: 64 }, (_, x) => x).filter(x => !reserved.has(x));
  const rest = exactCover(candidates, points);
  if (!rest) throw Error("No common partition for " + seed);
  return [seed.slice(), ...rest];
}

function exactCover(candidates, points) {
  if (!points.length) return [];
  const counts = new Uint32Array(64);
  for (const candidate of candidates) {
    for (const x of candidate.row) counts[x]++;
  }
  let pivot = points[0];
  for (const x of points) if (counts[x] < counts[pivot]) pivot = x;
  if (!counts[pivot]) return;
  for (const candidate of candidates) {
    if (!candidate.row.includes(pivot)) continue;
    if (points.length === 8) return [candidate.row];
    const disjoint = candidates.filter(r => !(r.lo & candidate.lo) && !(r.hi & candidate.hi));
    const uncovered = points.filter(x => !candidate.row.includes(x));
    const rest = exactCover(disjoint, uncovered);
    if (rest) return [candidate.row, ...rest];
  }
}
