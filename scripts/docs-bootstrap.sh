#!/usr/bin/env bash
# docs-bootstrap.sh — install the docs-system kit into a target repo.
#
# Idempotent: re-running won't clobber a real REGISTRY/GLOSSARY or duplicate the rule.
#
# Usage:
#   <docs-system>/scripts/docs-bootstrap.sh [target-repo-root]   # default: .
#
# Reads <target>/.docs-system.conf (see docs-system.conf.example) or uses defaults.
set -euo pipefail

KIT_ROOT="$(cd "$(dirname "$0")/.." && pwd)"     # the docs-system repo root
# Self-contained fallback: if the kit didn't travel with the script (e.g. only the
# scripts were imported into an agent), fetch it from the remote.
DOCS_SYSTEM_REPO="${DOCS_SYSTEM_REPO:-https://github.com/matheusmlopess/docs-system}"
DOCS_SYSTEM_REF="${DOCS_SYSTEM_REF:-}"
if [ ! -d "$KIT_ROOT/kit/documentation" ]; then
  echo "  • kit not found next to the script — fetching from $DOCS_SYSTEM_REPO ..."
  _tmpkit="$(mktemp -d)"
  if [ -n "$DOCS_SYSTEM_REF" ]; then git clone --depth 1 --branch "$DOCS_SYSTEM_REF" "$DOCS_SYSTEM_REPO" "$_tmpkit" >/dev/null 2>&1
  else git clone --depth 1 "$DOCS_SYSTEM_REPO" "$_tmpkit" >/dev/null 2>&1; fi || { echo "error: could not fetch kit from $DOCS_SYSTEM_REPO" >&2; exit 1; }
  KIT_ROOT="$_tmpkit"
fi
target="${1:-.}"
target="$(cd "$target" && pwd)"
cd "$target"

# ── config (defaults, overridable by .docs-system.conf) ─────────────────────
PROJECT_NAME="$(basename "$target")"
DOCS_DIR="docs"
AGENT_RULES="AGENTS.md"
PLAN_BUCKET="specs/docs/approvedPlans"
CATEGORY_FOLDERS="documentation features testing reviews changes PLANS"
KEEP_AT_ROOT="README.md WAVE-PLAN.md FUTURE-WORK.md"
KEEP_AS_IS="documentation ddd assets"
# shellcheck disable=SC1091
[ -f .docs-system.conf ] && . ./.docs-system.conf

subst() { sed -e "s#{{PROJECT}}#${PROJECT_NAME}#g" \
              -e "s#{{PLAN_BUCKET}}#${PLAN_BUCKET}#g" \
              -e "s#{{REGISTRY_PATH}}#${DOCS_DIR}/documentation/DOCUMENTATION-REGISTRY.md#g" \
              -e "s#{{QUICKSTART_PATH}}#${DOCS_DIR}/documentation/DOCUMENTATION-QUICK-START.md#g" \
              -e "s#{{TAXONOMY_PATH}}#${DOCS_DIR}/documentation/DOCUMENTATION-TAXONOMY.md#g" ; }

today="$(date +%F)"

echo "▶ docs-bootstrap → $target"
echo "  project=$PROJECT_NAME docs=$DOCS_DIR rules=$AGENT_RULES plan_bucket=${PLAN_BUCKET:-<none>}"

# 1. scaffold category folders (+ .gitkeep so empty ones are tracked)
for d in $CATEGORY_FOLDERS; do mkdir -p "$DOCS_DIR/$d"; [ -z "$(ls -A "$DOCS_DIR/$d" 2>/dev/null)" ] && : > "$DOCS_DIR/$d/.gitkeep"; done

# 2. install the documentation/ governance docs (skip if already present)
install_doc() {  # <kit-relative> <dest>
  local src="$KIT_ROOT/kit/$1" dst="$2"
  if [ -e "$dst" ]; then echo "  • keep (exists): $dst"; return; fi
  subst < "$src" > "$dst"; echo "  + $dst"
}
install_doc documentation/DOCUMENTATION-TAXONOMY.md   "$DOCS_DIR/documentation/DOCUMENTATION-TAXONOMY.md"
install_doc documentation/DOCUMENTATION-TEMPLATES.md  "$DOCS_DIR/documentation/DOCUMENTATION-TEMPLATES.md"
install_doc documentation/DOCUMENTATION-QUICK-START.md "$DOCS_DIR/documentation/DOCUMENTATION-QUICK-START.md"
install_doc documentation/DOCUMENTATION-REGISTRY.md   "$DOCS_DIR/documentation/DOCUMENTATION-REGISTRY.md"
install_doc documentation/GLOSSARY.md                 "$DOCS_DIR/documentation/GLOSSARY.md"
install_doc documentation/README.md                   "$DOCS_DIR/documentation/README.md"

# stamp dates on freshly-installed governance docs that still carry the kit's placeholder date
for f in "$DOCS_DIR"/documentation/*.md; do
  sed -i "s#<!-- date: KIT -->#<!-- date: $today -->#; s#<!-- last-updated: KIT -->#<!-- last-updated: $today -->#" "$f" 2>/dev/null || true
done

# 3. install the four scripts
mkdir -p scripts
for s in docs-compile.sh docs-append.sh docs-bootstrap.sh docs-migrate.sh; do
  cp "$KIT_ROOT/scripts/$s" "scripts/$s"; chmod +x "scripts/$s"
done
echo "  + scripts/{docs-compile,docs-append,docs-bootstrap,docs-migrate}.sh"

# 4. wire the doc rule into the agent rules file (idempotent)
if grep -qs "Header markers (classification / date / last-updated)" "$AGENT_RULES" 2>/dev/null; then
  echo "  • rule already present in $AGENT_RULES"
else
  mkdir -p "$(dirname "$AGENT_RULES")"
  if [ ! -f "$AGENT_RULES" ]; then printf '# Agent rules — %s\n\n' "$PROJECT_NAME" > "$AGENT_RULES"; fi
  { echo; echo "---"; echo; subst < "$KIT_ROOT/kit/rule-snippet.md"; } >> "$AGENT_RULES"
  echo "  + appended doc rule → $AGENT_RULES"
fi

cat <<EOF

✓ kit installed. Next:
   scripts/docs-migrate.sh --dry-run .     # review the classify/move plan
   scripts/docs-migrate.sh --apply .       # git mv + markers + reference sweep
   for d in $CATEGORY_FOLDERS; do scripts/docs-compile.sh "$DOCS_DIR/\$d"; done
   # then reseed $DOCS_DIR/documentation/DOCUMENTATION-REGISTRY.md and edit GLOSSARY.md
EOF
