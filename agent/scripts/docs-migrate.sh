#!/usr/bin/env bash
# docs-migrate.sh — classify, date, move, and marker-stamp existing docs into the
# category-folder layout (TYPE-NAME-DATE.md). --dry-run is the DEFAULT and prints a
# plan; --apply performs git mv + marker insertion + a reference sweep.
#
# Usage:
#   scripts/docs-migrate.sh [--dry-run|--apply] [target-repo-root]
#
# Classification is by filename prefix; unknown prefixes are reported NEEDS-REVIEW
# and never auto-moved. Dates come from the <!-- date --> marker, else git first
# commit, else a YYYY-MM-DD in the filename, else today.
set -euo pipefail

mode="dry"; target="."
for a in "$@"; do case "$a" in
  --dry-run) mode="dry";;
  --apply)   mode="apply";;
  *)         target="$a";;
esac; done
target="$(cd "$target" && pwd)"; cd "$target"

DOCS_DIR="docs"; PLAN_BUCKET="specs/docs/approvedPlans"
KEEP_AT_ROOT="README.md WAVE-PLAN.md FUTURE-WORK.md"; KEEP_AS_IS="documentation ddd assets"
# shellcheck disable=SC1091
[ -f .docs-system.conf ] && . ./.docs-system.conf
today="$(date +%F)"

# prefix → (CLASS folder) mapping
classify() { # echoes "CLASS<TAB>folder"  (folder empty = keep at root)
  case "$1" in
    FEATURE-*)                                   echo "FEATURE	features";;
    TESTING-*)                                   echo "TESTING	testing";;
    DESIGN-*|ANALYSIS-*|REVIEW-*|INDEX-*|IMPLEMENTATION-*) echo "REVIEW	reviews";;
    GAPS-*|GAP-*)                                echo "GAPS	reviews";;
    DOCUMENTATION-VERIFICATION*)                 echo "REVIEW	reviews";;
    DOCUMENTATION-*|GLOSSARY*)                   echo "REVIEW	documentation";;
    CHANGE-*)                                    echo "CHANGE	changes";;
    STUDY-*)                                     echo "STUDY	studies";;
    ARCHITECTURE-*)                              echo "ARCHITECTURE	architecture";;
    PLAN-*)                                      echo "PLAN	PLANS";;
    SUMMARY-*)                                   echo "SUMMARY	";;
    *)                                           echo "?	";;
  esac
}
norm_prefix() { sed -E 's/^GAP-/GAPS-/'; }   # known normalizations
doc_date() { local f="$1" d
  d="$(grep -m1 '<!-- date:' "$f" 2>/dev/null | grep -oE '[0-9]{4}-[0-9]{2}-[0-9]{2}' | head -1)"; [ -n "$d" ] && { echo "$d"; return; }
  d="$(git log --diff-filter=A --format=%ad --date=short -- "$f" 2>/dev/null | tail -1)"; [ -n "$d" ] && { echo "$d"; return; }
  d="$(basename "$f" | grep -oE '[0-9]{4}-[0-9]{2}-[0-9]{2}' | head -1)"; echo "${d:-$today}"; }
in_list() { case " $2 " in *" $1 "*) return 0;; esac; return 1; }

mapfile_tmp="$(mktemp)"   # old<TAB>new<TAB>class<TAB>date
review_tmp="$(mktemp)"

# Gather candidates: loose *.md in DOCS_DIR root + already-foldered docs missing a date.
candidates() {
  find "$DOCS_DIR" -maxdepth 1 -type f -name '*.md' 2>/dev/null
  for d in $(ls -d "$DOCS_DIR"/*/ 2>/dev/null); do
    b="$(basename "$d")"; in_list "$b" "$KEEP_AS_IS" && continue
    find "$d" -maxdepth 1 -type f -name '*.md' ! -name 'README.md' ! -name 'MEMORIAL.md' 2>/dev/null
  done
}

while IFS= read -r f; do
  [ -e "$f" ] || continue
  base="$(basename "$f")"
  in_list "$base" "$KEEP_AT_ROOT" && continue
  nb="$(printf '%s' "$base" | norm_prefix)"
  IFS=$'\t' read -r cls folder < <(classify "$nb")
  if [ "$cls" = "?" ]; then printf '%s\n' "$f" >> "$review_tmp"; continue; fi
  date="$(doc_date "$f")"
  stem="${nb%.md}"
  # ensure a trailing -YYYY-MM-DD (don't double-date)
  if printf '%s' "$stem" | grep -qE '[0-9]{4}-[0-9]{2}-[0-9]{2}$'; then newname="$stem.md"; else newname="$stem-$date.md"; fi
  # governance docs keep their name (no date suffix) and live in documentation/
  [ "$folder" = "documentation" ] && newname="$stem.md"
  if [ -n "$folder" ]; then new="$DOCS_DIR/$folder/$newname"; else new="$DOCS_DIR/$newname"; fi
  [ "$f" = "$new" ] && continue
  printf '%s\t%s\t%s\t%s\n' "$f" "$new" "$cls" "$date" >> "$mapfile_tmp"
done < <(candidates | sort -u)

# collision guard: if >1 source resolves to the SAME target, don't move them —
# flag for human review instead of letting the later git mv silently overwrite.
dups="$(cut -f2 "$mapfile_tmp" | sort | uniq -d)"
if [ -n "$dups" ]; then
  kept="$(mktemp)"
  while IFS=$'\t' read -r o n c d; do
    if printf '%s\n' "$dups" | grep -qxF "$n"; then
      printf '%s   [collision -> %s]\n' "$o" "$n" >> "$review_tmp"
    else
      printf '%s\t%s\t%s\t%s\n' "$o" "$n" "$c" "$d" >> "$kept"
    fi
  done < "$mapfile_tmp"
  mv "$kept" "$mapfile_tmp"
fi

echo "▶ docs-migrate ($mode) → $target"
echo
printf '%-52s  %-44s  %-10s  %s\n' "FROM" "TO" "CLASS" "DATE"
printf '%-52s  %-44s  %-10s  %s\n' "----" "--" "-----" "----"
while IFS=$'\t' read -r o n c d; do printf '%-52s  %-44s  %-10s  %s\n' "$o" "$n" "$c" "$d"; done < "$mapfile_tmp"
moves=$(wc -l < "$mapfile_tmp" | tr -d ' ')
if [ -s "$review_tmp" ]; then echo; echo "NEEDS-REVIEW (not moved — unknown prefix or target collision):"; sed 's/^/  • /' "$review_tmp"; fi
echo; echo "  $moves move(s)."

if [ "$mode" = "dry" ]; then
  echo "  (dry-run — nothing changed. Re-run with --apply to perform the moves.)"
  rm -f "$mapfile_tmp" "$review_tmp"; exit 0
fi

# ── APPLY ───────────────────────────────────────────────────────────────────
while IFS=$'\t' read -r o n c d; do
  mkdir -p "$(dirname "$n")"
  git mv "$o" "$n" 2>/dev/null || mv "$o" "$n"
  # insert markers after the first version line if classification missing
  if ! grep -q '<!-- classification:' "$n"; then
    if grep -q '<!-- version:' "$n"; then
      perl -0777 -i -pe "s/(<!-- version:[^\n]*-->\n)/\${1}<!-- classification: $c -->\n<!-- date: $d -->\n<!-- last-updated: $today -->\n/" "$n"
    else
      perl -0777 -i -pe "s/^(# [^\n]*\n)/\$1<!-- version: 1.0.0 -->\n<!-- classification: $c -->\n<!-- date: $d -->\n<!-- last-updated: $today -->\n/m" "$n"
    fi
  fi
done < "$mapfile_tmp"

# reference sweep: old-basename → new-path (basename-anchored, .md-bounded)
sweep="$(mktemp)"
while IFS=$'\t' read -r o n c d; do
  printf 's#%s#%s#g\n' "$(printf '%s' "$o" | sed 's/[].[*^$/]/\\&/g')" "$n" >> "$sweep"
  ob="$(basename "$o" | sed 's/[].[*^$/]/\\&/g')"
  printf 's#\\bdocs/%s\\b#%s#g\n' "$ob" "$n" >> "$sweep"
done < "$mapfile_tmp"
grep -rIl --include='*.md' --include='*.yml' . 2>/dev/null | grep -vE 'node_modules|/\.git/' | while read -r f; do
  sed -i -f "$sweep" "$f" 2>/dev/null || true
done

echo
echo "✓ applied $moves move(s) + markers + reference sweep."
echo "  root now: $(find "$DOCS_DIR" -maxdepth 1 -name '*.md' -printf '%f ' 2>/dev/null)"
echo "  next: rebuild compendiums →  for d in */; do scripts/docs-compile.sh \"$DOCS_DIR/\$d\"; done"
rm -f "$mapfile_tmp" "$review_tmp" "$sweep"
