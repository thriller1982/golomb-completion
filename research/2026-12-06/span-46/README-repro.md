Verified evidence for the 64-point Golomb ruler completion and circular packing problems.

For the span bound T in the archive name: g++ -std=c++20 -O3 audit-windows.cpp -o audit-windows; then ./audit-windows T cert-38.txt cert-hall-39-T.txt (replace T in both places). FULL_WINDOW_AUDIT_OK is printed only if every normalized ruler of each span 37 through T has certificates for every legal placement. The separate Lean baseline proves spans <=36. This is a finite computer-assisted extension, not a Lean proof.

For the circular result: g++ -std=c++20 -O3 audit-circular.cpp -o audit-circular; then ./audit-circular. Two exact-cover refutations and a seven-ruler certificate give the exact packing number. A circular ruler here means every cut is valid; one antipodal pair is allowed.

Input rows are plain text. A set is encoded as a 64-bit hex mask; bit x is mark x. In the window archives fields are normalized seed mask, starting translation (decimal), window size (decimal), then seven witness masks at the starting translation. During a window translate all rows together modulo 64. The cert checker uses direct ordinary differences, not the generator's fixed-arc criterion.

For the exact 88-point minimum for tiling by identical eight-mark rulers, build tile-eight.cpp with a C++20 compiler and run it. Unsatisfiable offset cliques are checked for 72 and 80 points; the 88-point witness is checked directly.

The strict signed-difference version is audited by tile-eight-strict.cpp and has exact minimum 96 points. The all-input count is in full-input-audit.log (its exit 1 is expected for quantified placements without completion witnesses).
