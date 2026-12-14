#!/usr/bin/env bash
# Parallel per-target elaboration gate for Res-Nova.
# Reuses the EXACT TARGETS list from verify_all_proofs.sh (single source of
# truth) and replicates its per-target checks: lean exit status, no sorry,
# standard axiom footprint only, no custom `axiom` declarations.
# Skips targets already verified OK by the sequential gate run and the file
# currently being elaborated there (passed as $1, space-separated).
set -uo pipefail
cd "$(dirname "$0")"
LAKE="${LAKE:-$HOME/.elan/bin/lake}"
STD_AXIOMS='propext|Classical.choice|Quot.sound'
OUT="${OUT:-/tmp/lean_gate_parallel}"
JOBS="${JOBS:-3}"
SKIP=" ${*:-} "
mkdir -p "$OUT"

mapfile -t TARGETS < <(sed -n '/^TARGETS=(/,/^)$/p' verify_all_proofs.sh \
  | grep -oE '[A-Za-z0-9_/.]+\.lean' | grep -v '^verify_all_proofs\.sh$')

run_one() {
  f="$1"; out="$2"
  o="$("$LAKE" env lean "$f" 2>&1)"; st=$?
  {
    if [ "$st" -ne 0 ]; then echo "FAIL $f lean_exit=$st"; echo "$o" | grep -i error | head -3; exit 0; fi
    if grep -qE "uses [\x27\x60]sorry[\x27\x60]" <<<"$o"; then echo "FAIL $f sorry"; exit 0; fi
    if grep 'depends on axioms' <<<"$o" | grep -oP '(?<=\[).*(?=\])' | tr ',' '\n' | sed 's/ //g' \
         | grep -vE "^($STD_AXIOMS)$" | grep -q .; then echo "FAIL $f nonstandard_axioms"; grep 'depends on axioms' <<<"$o"; exit 0; fi
    if grep -qE '^\s*axiom\s' "$f"; then echo "FAIL $f custom_axiom_decl"; exit 0; fi
    echo "OK $f"
  } > "$out"
}
export -f run_one
export LAKE STD_AXIOMS

printf '%s\n' "${TARGETS[@]}" | while read -r f; do
  case "$SKIP" in *" $f "*) continue;; esac
  printf '%s\n' "$f"
done | xargs -P "$JOBS" -I{} bash -c 'run_one "$1" "'"$OUT"'/$1.result"' _ {}

ok=0; fail=0
for f in "${TARGETS[@]}"; do
  r="$OUT/$f.result"
  [ -f "$r" ] || continue
  if head -1 "$r" | grep -q '^OK'; then ok=$((ok+1)); else fail=$((fail+1)); fi
done
echo "parallel results: $ok OK, $fail FAIL (of files attempted)"
grep -l '^FAIL' "$OUT"/*.result 2>/dev/null | while read -r r; do echo "--- $r"; head -4 "$r"; done
