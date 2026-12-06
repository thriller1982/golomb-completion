# Golomb completion: Lean kernel verification

Scope: span at most 36. No claim is made for spans 37–63.
Run bash verify-linux.sh from a fresh extraction with Lean v4.14.0, Node.js and flock on PATH. The script uses a single Lean worker and caps its memory. Keep .proof-build absent for a clean build.
The successful cloud logs are kernel-home-run.log and coverage-sidecar.log. The latter records coverage modules built concurrently under a separate memory limit and reused by the main script.
Inspect Golomb.lean for the theorem and #print axioms. The only reported axioms are propext, Classical.choice and Quot.sound. audit.mjs independently checks 8,347,680 normalized subsets and 1,366 placements.
