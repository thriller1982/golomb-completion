#!/usr/bin/env bash
set -Eeuo pipefail
export PATH="$HOME/.elan/bin:$PATH"
cd -- "$(dirname -- "$0")"
export LC_ALL=C.UTF-8
exec 8>.proof-build.lock
flock -n 8 || { echo 'Another verification is running.'; exit 1; }
ulimit -v 10485760
command -v lean
lean --version
command -v node
export LEAN_PATH="$PWD/.proof-build"
mkdir -p "$LEAN_PATH"
build() {
  local src="$1" out="$LEAN_PATH/${1%.lean}.olean" tmp
  mkdir -p -- "$(dirname -- "$out")"
  if [[ -s "$out" && "$out" -nt "$src" ]] && [[ "$out" != "$LEAN_PATH/Golomb.olean" ]]; then
    echo "[cached] $src"
    return
  fi
  tmp="${out%.olean}.pending.olean"
  printf '[%s] %s\n' "$(date -Is)" "$src"
  time -p lean -j 1 -M 8192 -DwarningAsError=true -o "$tmp" "$src"
  mv -f -- "$tmp" "$out"
}
build Certificates.lean
build Golomb/Core.lean
build Golomb/Check.lean
build Golomb/Placements.lean
build Golomb/NormalizedSearch.lean
build Golomb/CoverageCore.lean
for i in 0 1 2 3 4 5; do build "Golomb/VerifiedBank/Block$i.lean"; done
build Golomb/VerifiedBank.lean
for i in $(seq 0 11); do build "Golomb/Cover$i.lean"; done
build Golomb/Coverage.lean
build Golomb.lean
ax=$(lean -j 1 -M 8192 --trust=0 -DwarningAsError=true Golomb.lean)
printf '%s\n' "$ax"
grep -Fx "'Golomb.short_ruler_completion' depends on axioms: [propext, Classical.choice, Quot.sound]" <<<"$ax"
node audit.mjs
echo 'GOLOMB_VERIFY_COMPLETE'
