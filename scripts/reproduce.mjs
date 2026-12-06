#!/usr/bin/env node
// Release asset integrity, safe installation, and sequential verifier replay.
import assert from "node:assert/strict";
import { createHash } from "node:crypto";
import { createReadStream, openSync, closeSync, constants, copyFileSync, cpSync, existsSync, lstatSync, mkdirSync, mkdtempSync, readFileSync, realpathSync, rmSync, unlinkSync } from "node:fs";
import { spawnSync } from "node:child_process";
import { tmpdir } from "node:os";
import { basename, dirname, join, resolve } from "node:path";
import { fileURLToPath } from "node:url";
import { parseArgs } from "node:util";

const repo = fileURLToPath(new URL("../", import.meta.url));
const research = join(repo, "research", "2026-12-06");
const baseline = join(research, "lean-baseline");
const prior = join(research, "span-46");
const round2 = join(research, "round-2");
const final = join(round2, "final-linear");
const installed = join(final, "certificates");
const manifestPath = join(final, "golomb-final-manifest.json");
const auditPath = join(final, "golomb-final-independent-audit.log");
const knownManifest = "edc55ae735df1081bd4e3df194aa8eb22103ffd61cc29b8bc55d1b2c8a41151c";
const knownAudit = "7de0e0664291264462bda86e6b9a2b417b94667e8c1333b39d28221552292c3d";
const bundles = [
  [47, 52, "3ef464acc6d0fc59b1af851f8be0120142c1d1a30a5260139bb841909f8d733a"],
  [53, 55, "d4e6a7665d756cff0bdafa8a58df231e4003076d8efb4baf3d00516f15fa231d"],
  [56, 58, "85f1daa21a7599bfba5b14b0ac1f0462ae1a03d1f192b61fef750c0bcd4fcd77"],
  [59, 61, "b748e41edf2c3f8dd18faf176f58207a60caab26aa58e353db7181a21735b44b"],
  [62, 63, "c79c651a144b7a7473b5e57a99fd5d90ceb0b46c30aa3c5bd5c7811562b44aae"],
];

function usage() {
  console.log([
    "Usage: node scripts/reproduce.mjs MODE [--assets DIR] [--output DIR]",
    "  check    Verify the manifest, saved audit, and 17 individual archives; default.",
    "  import   Verify and install individual archives or five original bundles from --assets.",
    "  package  Copy the 17 verified original archives to a new --output directory.",
    "  replay   Check and replay Lean, C++ and Node verifiers (Linux/WSL).",
    "  small    Replay only the circular/tiling Node and short-ruler coverage sidecars.",
    "For check/replay, --assets may point directly to the directory of 17 individual archives.",
  ].join("\n"));
}

async function hash(path) {
  assert(lstatSync(path).isFile(), "Not a regular file: " + path);
  const digest = createHash("sha256");
  for await (const chunk of createReadStream(path)) digest.update(chunk);
  return digest.digest("hex");
}

function run(cmd, args, opts = {}) {
  const { cwd = repo, capture = false, output = null } = opts;
  const stdio = output !== null ? ["ignore", output, "inherit"]
    : capture ? ["ignore", "pipe", "inherit"] : "inherit";
  const result = spawnSync(cmd, args, { cwd, env: process.env, stdio,
    encoding: "utf8", maxBuffer: 8 * 1024 * 1024 });
  if (result.error) throw result.error;
  if (result.status !== 0) throw new Error(cmd + " failed: " + (result.signal ?? result.status));
  return result.stdout ?? "";
}

function lineOutput(cmd, args, match, cwd) {
  const out = run(cmd, args, { cwd, capture: true });
  process.stdout.write(out);
  assert(match.test(out), "Expected acceptance marker not found for " + args[0]);
  return out;
}

async function loadManifest() {
  assert.equal(await hash(manifestPath), knownManifest, "Manifest SHA-256");
  assert.equal(await hash(auditPath), knownAudit, "Saved independent audit SHA-256");
  const m = JSON.parse(readFileSync(manifestPath, "utf8"));
  assert.equal(m.lean_max_span, 36);
  assert.equal(m.lean_placements, 1366);
  assert.equal(m.prior_certificate_max_span, 46);
  assert.equal(m.prior_total_placements, 798288);
  assert.equal(m.all_placements, 32279590);
  assert.equal(m.new_spans.length, 17);
  let placements = m.prior_total_placements, shapes = 40814 + 48, bytes = 0;
  let candidates = 53524680;
  for (const [i, row] of m.new_spans.entries()) {
    assert.equal(row.span, i + 47);
    assert.equal(row.file, "golomb-span-" + row.span + ".tar.gz");
    assert.match(row.sha256, /^[0-9a-f]{64}$/);
    for (const key of ["bytes", "candidates", "normalized", "placements", "certificates"])
      assert(Number.isSafeInteger(row[key]) && row[key] > 0, "Invalid " + key + ": " + row.file);
    assert.equal(row.placements, row.normalized * (64 - row.span));
    placements += row.placements;
    shapes += row.normalized;
    candidates += row.candidates;
    bytes += row.bytes;
  }
  assert.equal(placements, m.all_placements);
  assert.equal(shapes, 7066918);
  assert.equal(candidates, 553270671);
  assert.equal(bytes, 670328249);
  const audit = readFileSync(auditPath, "utf8");
  assert.match(audit, /^FULL_WINDOW_AUDIT_OK\r?$/m);
  assert.match(audit,
    /^unpruned 553270671 input shapes 7066870 placements 32278224 certificate lines 14625875 window placements 16139112 missing 0 contiguous_through 63\r?$/m);
  for (const row of m.new_spans) {
    assert(audit.split(/\r?\n/).includes(row.span + " shapes " + row.normalized +
      " placements " + row.placements + " uncovered 0 complete-shapes " + row.normalized),
      "Saved audit disagrees with manifest at span " + row.span);
  }
  return m.new_spans;
}

async function checkArchive(path, row) {
  const st = lstatSync(path);
  assert(st.isFile(), "Not a regular file: " + path);
  assert.equal(st.size, row.bytes, "Size: " + path);
  assert.equal(await hash(path), row.sha256, "SHA-256: " + path);
}

async function checkAll(dir, rows) {
  const missing = rows.filter(row => !existsSync(join(dir, row.file))).map(row => row.file);
  if (missing.length) throw new Error("Missing archives in " + dir + ": " + missing.join(", "));
  for (const row of rows) await checkArchive(join(dir, row.file), row);
  console.log("ASSET_CHECK_OK 17/17 archives; 670328249 bytes; 32279590 placements recorded");
}

function withScratch(fn) {
  const base = realpathSync(tmpdir());
  const tmp = mkdtempSync(join(base, "golomb-replay-"));
  return Promise.resolve().then(() => fn(tmp)).finally(() => {
    assert.equal(dirname(tmp), base, "Scratch directory not in intended temp location");
    assert.equal(realpathSync(tmp), tmp, "Scratch directory unexpectedly redirected");
    rmSync(tmp, { recursive: true });
  });
}

async function importAssets(dir, rows) {
  if (rows.every(row => existsSync(join(dir, row.file)))) {
    await checkAll(dir, rows);
    await install(dir, rows);
    return;
  }
  await withScratch(async tmp => {
    for (const [lo, hi, digest] of bundles) {
      const file = join(dir, "golomb-final-" + lo + "-" + hi + ".tar");
      assert.equal(await hash(file), digest, "Outer bundle SHA-256: " + file);
      const members = run("tar", ["-tf", file], { capture: true }).trim().split(/\r?\n/);
      const expected = rows.filter(row => lo <= row.span && row.span <= hi).map(row => row.file);
      assert.deepEqual(members, expected, "Unexpected bundle members: " + file);
      // Exact trusted outer hash plus the strict member allowlist above.
      run("tar", ["-xf", file, "-C", tmp]);
    }
    await checkAll(tmp, rows);
    await install(tmp, rows);
  });
}

async function install(dir, rows) {
  mkdirSync(installed, { recursive: true });
  assert(lstatSync(installed).isDirectory(), "Certificate directory is not a real directory");
  for (const row of rows) {
    const dest = join(installed, row.file);
    if (existsSync(dest)) await checkArchive(dest, row);
    else copyFileSync(join(dir, row.file), dest, constants.COPYFILE_EXCL);
  }
  await checkAll(installed, rows);
}

async function packageAssets(dir, out, rows) {
  await checkAll(dir, rows);
  mkdirSync(out); // Require a new directory; never replace existing files.
  for (const row of rows) copyFileSync(join(dir, row.file), join(out, row.file), constants.COPYFILE_EXCL);
  copyFileSync(manifestPath, join(out, "golomb-final-manifest.json"), constants.COPYFILE_EXCL);
  copyFileSync(auditPath, join(out, "golomb-final-independent-audit.log"), constants.COPYFILE_EXCL);
  await checkAll(out, rows);
  console.log("RELEASE_ASSETS_READY " + out);
}

function small() {
  const node = process.execPath;
  lineOutput(node, ["--max-old-space-size=512", "audit.mjs"], /\bplacements:\s*1366\b/, baseline);
  const circle = lineOutput(node, ["--max-old-space-size=512", join(research, "audit-circular.mjs")],
    /^CIRCULAR_AUDIT_OK exact packing number = 7\r?$/m);
  assert.match(circle, /^STRICT_CIRCULAR_AUDIT_OK exact packing number = 7\r?$/m);
  const tile = lineOutput(node, ["--max-old-space-size=512", join(research, "audit-tiling.mjs")],
    /^STRICT_TILING_AUDIT_OK 96\r?$/m);
  assert.match(tile, /^TILING_AUDIT_OK 88\r?$/m);
  lineOutput(node, ["--max-old-space-size=512", join(round2, "audit-circular-extension.mjs")],
    /^OPTIMAL_CIRCULAR_EXTENSION_AUDIT_OK\r?$/m);
  console.log("PORTABLE_SIDECARS_OK");
}

async function replay(dir, rows) {
  assert.equal(process.platform, "linux", "Full replay needs Linux or WSL2; use check/small on Windows.");
  await checkAll(dir, rows);
  await withScratch(tmp => {
    const leanDir = join(tmp, "lean-baseline");
    // Run the unchanged historical script in a clean source copy, never against cached .olean files.
    cpSync(baseline, leanDir, { recursive: true,
      filter: file => ![".lake", ".proof-build", ".proof-build.lock"].includes(basename(file)) &&
        !file.endsWith(".olean") && !file.endsWith(".ilean") });
    const version = run("lean", ["--version"], { cwd: leanDir, capture: true });
    assert.match(version, /\bversion 4\.14\.0(?:,|\s)/, "Lean v4.14.0 required in replay");
    const lean = lineOutput("bash", ["verify-linux.sh"], /^GOLOMB_VERIFY_COMPLETE\r?$/m, leanDir);
    assert.match(lean,
      /^'Golomb\.short_ruler_completion' depends on axioms: \[propext, Classical\.choice, Quot\.sound\]\r?$/m);
    const names = [
      "h78_construction",
      "seven_folded_parts_and_ordinary_residual",
      "folded_translate_construction_88",
      "strict_translate_construction_96",
    ];
    const witnessOut = run("lean", ["-j", "1", "-M", "1024", "--trust=0",
      "-DwarningAsError=true", "formal/Witnesses.lean"], { capture: true });
    process.stdout.write(witnessOut);
    assert.deepEqual(witnessOut.trim().split(/\r?\n/),
      names.map(name => "'GolombRelease." + name + "' depends on axioms: [propext, Quot.sound]"),
      "Finite witness axiom summary differs");
    const compile = (source, name) => {
      const bin = join(tmp, name);
      run(process.env.CXX || "g++", ["-std=c++20", "-O3", source, "-o", bin]);
      return bin;
    };
    const h78 = compile(join(prior, "H78-witness.cpp"), "h78");
    lineOutput(h78, [], /^H\(7,8\)=56 WITNESS\b/m);
    const old = compile(join(final, "audit-windows.cpp"), "audit-windows");
    const oldOut = lineOutput(old, ["46", join(prior, "cert-38.txt"), join(prior, "cert-hall-39-46.txt")],
      /^FULL_WINDOW_AUDIT_OK\r?$/m);
    assert.match(oldOut, /^unpruned 53524680 input shapes 40814 placements 796922 .* missing 0 contiguous_through 46\r?$/m);
    const one = compile(join(round2, "linear-kit", "audit-one.cpp"), "audit-one");
    let checked = 798288;
    for (const row of rows) {
      const data = join(tmp, "current.txt");
      const fd = openSync(data, "wx");
      try { run("tar", ["-xOzf", join(dir, row.file), "cert-span-" + row.span + ".txt"], { output: fd }); }
      finally { closeSync(fd); }
      const n = String(row.span);
      const result = lineOutput(one, [n, n, data], /^FULL_WINDOW_AUDIT_OK\r?$/m);
      assert.match(result, new RegExp("^unpruned " + row.candidates + " input shapes " +
        row.normalized + " placements " + row.placements + " certificate lines " +
        row.certificates + " window placements \\d+ missing 0 contiguous_through " + n + "\\r?$", "m"));
      unlinkSync(data);
      checked += row.placements;
    }
    assert.equal(checked, 32279590);
  });
  small();
  console.log("FULL_RELEASE_REPLAY_OK 32279590 placements");
}

async function main() {
  const { values, positionals } = parseArgs({ options: {
    assets: { type: "string" }, output: { type: "string" }, help: { type: "boolean", short: "h" },
  }, allowPositionals: true });
  if (values.help) return usage();
  assert(positionals.length <= 1, "Expected exactly one mode");
  const mode = positionals[0] ?? "check";
  assert(["check", "import", "package", "replay", "small"].includes(mode), "Unknown mode: " + mode);
  assert(mode === "package" || !values.output, "--output is only valid for package");
  assert(mode !== "small" || !values.assets, "--assets is not used by small");
  if (mode === "small") return small();
  const dir = values.assets ? resolve(values.assets) : installed;
  const rows = await loadManifest();
  if (mode === "check") return checkAll(dir, rows);
  if (mode === "replay") return replay(dir, rows);
  if (mode === "import") {
    assert(values.assets, "import requires --assets");
    return importAssets(dir, rows);
  }
  assert(values.output, "package requires --output");
  return packageAssets(dir, resolve(values.output), rows);
}

main().catch(error => {
  console.error(error.message);
  process.exitCode = 1;
});
