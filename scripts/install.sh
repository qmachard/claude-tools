#!/usr/bin/env bash
# Install claude-tools into a host project as a git submodule and wire it up
# in the project's .claude/settings.json.
#
# Usage: ./scripts/install.sh /path/to/host-project [submodule-path]

set -euo pipefail

REPO_URL="git@github.com:qmachard/claude-tools.git"
MARKETPLACE="claude-tools"
PLUGIN="dev-framework"

die() { echo "error: $*" >&2; exit 1; }

TARGET="${1:-}"
SUBMODULE_PATH="${2:-.claude-tools}"

[ -n "$TARGET" ] || die "usage: $0 /path/to/host-project [submodule-path]"
[ -d "$TARGET" ] || die "not a directory: $TARGET"

cd "$TARGET"
git rev-parse --git-dir >/dev/null 2>&1 || die "not a git repository: $TARGET"
command -v python3 >/dev/null 2>&1 || die "python3 is required"

# --- submodule ---------------------------------------------------------------
if [ -e "$SUBMODULE_PATH" ]; then
  echo "→ $SUBMODULE_PATH already exists, skipping submodule add"
else
  echo "→ adding submodule at $SUBMODULE_PATH"
  git submodule add "$REPO_URL" "$SUBMODULE_PATH"
fi

# --- settings ----------------------------------------------------------------
mkdir -p .claude
SETTINGS=".claude/settings.json"
[ -f "$SETTINGS" ] || echo '{}' > "$SETTINGS"

echo "→ updating $SETTINGS"
SUBMODULE_PATH="$SUBMODULE_PATH" \
MARKETPLACE="$MARKETPLACE" \
PLUGIN="$PLUGIN" \
SETTINGS="$SETTINGS" \
python3 <<'PY'
import json, os, sys

path = os.environ["SETTINGS"]
marketplace = os.environ["MARKETPLACE"]
plugin = os.environ["PLUGIN"]
submodule = os.environ["SUBMODULE_PATH"]

with open(path) as f:
    raw = f.read().strip() or "{}"
try:
    settings = json.loads(raw)
except json.JSONDecodeError as e:
    sys.exit(f"error: {path} is not valid JSON ({e})")

settings.setdefault("extraKnownMarketplaces", {})[marketplace] = {
    "source": {"source": "directory", "path": f"./{submodule}"}
}
settings.setdefault("enabledPlugins", {})[f"{plugin}@{marketplace}"] = True

with open(path, "w") as f:
    json.dump(settings, f, indent=2)
    f.write("\n")
PY

cat <<EOF

Done. Next steps:

  git add .gitmodules $SUBMODULE_PATH $SETTINGS
  git commit -m "✨ Add claude-tools framework"

Then in Claude Code: /reload-plugins
EOF
