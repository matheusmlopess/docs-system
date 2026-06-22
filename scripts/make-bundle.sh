#!/usr/bin/env bash
# make-bundle.sh — package agent/ into a portable bundle ZIP that
# `agentfactory-gen import <bundle.zip>` imports in FULL (skills + commands + docs + scripts).
#
# Unlike `import --from-git <url>` (auto-retrofit, which only carries scripts), a pre-built
# bundle ZIP with agent-manifest.json at the archive root imports every declared resource.
#
# Usage: scripts/make-bundle.sh [out.zip]   (default: dist/docs-system-agent.zip)
set -euo pipefail
repo="$(cd "$(dirname "$0")/.." && pwd)"
out="${1:-$repo/dist/docs-system-agent.zip}"
mkdir -p "$(dirname "$out")"
python3 - "$repo/agent" "$out" <<'PY'
import sys, os, zipfile
root, out = sys.argv[1], sys.argv[2]
with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as z:
    for dp, _, fn in os.walk(root):
        if os.sep + ".git" in dp: continue
        for f in fn:
            full = os.path.join(dp, f)
            z.write(full, os.path.relpath(full, root))   # agent-manifest.json at archive root
print("✓ bundle:", out)
PY
echo "  import with:  agentfactory-gen import $out --allow-scripts"
