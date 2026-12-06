#!/usr/bin/env bash
# Independent certificate replay; not the search program.
set -euo pipefail
cd "$(dirname -- "$0")"
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
g++ -std=c++20 -O3 audit-windows.cpp -o "$tmp/audit-windows"
prior=../../span-46
"$tmp/audit-windows" 46 "$prior/cert-38.txt" "$prior/cert-hall-39-46.txt" > "$tmp/prior.log"
grep -Fx FULL_WINDOW_AUDIT_OK "$tmp/prior.log"
g++ -std=c++20 -O3 ../linear-kit/audit-one.cpp -o "$tmp/audit-one"
for span in $(seq 47 63); do
  tar -xOzf "certificates/golomb-span-$span.tar.gz" "cert-span-$span.txt" > "$tmp/cert.txt"
  "$tmp/audit-one" "$span" "$span" "$tmp/cert.txt"
done
printf 'Replay complete for spans 37–63. See ../../lean-baseline/README-kernel.md for spans up to 36.\n'
