#!/usr/bin/env bash
# Declare the claude-tools marketplace in a host project's .claude/settings.json,
# so the plugin is available in remote (cloud) sessions for that project.
#
# Local sessions don't need this: install the plugin once at user scope with
#   claude plugin marketplace add https://github.com/qmachard/claude-tools.git
#   claude plugin install dev-framework@claude-tools
#
# Usage: ./scripts/install.sh /path/to/host-project

set -euo pipefail

# HTTPS, not the owner/repo shorthand: the shorthand clones over SSH, and a cloud
# session VM has no SSH key. HTTPS authenticates through the GitHub proxy in the
# cloud, and through `gh auth setup-git` locally.
REPO_URL="https://github.com/qmachard/claude-tools.git"
MARKETPLACE="claude-tools"
PLUGIN="dev-framework"

die() { echo "error: $*" >&2; exit 1; }

TARGET="${1:-}"
[ -n "$TARGET" ] || die "usage: $0 /path/to/host-project"
[ -d "$TARGET" ] || die "not a directory: $TARGET"

cd "$TARGET"
command -v python3 >/dev/null 2>&1 || die "python3 is required"

mkdir -p .claude
SETTINGS=".claude/settings.json"
[ -f "$SETTINGS" ] || echo '{}' > "$SETTINGS"

echo "→ updating $SETTINGS"
REPO_URL="$REPO_URL" MARKETPLACE="$MARKETPLACE" PLUGIN="$PLUGIN" SETTINGS="$SETTINGS" \
python3 <<'PY'
import json, os, sys

path = os.environ["SETTINGS"]
marketplace = os.environ["MARKETPLACE"]
plugin = os.environ["PLUGIN"]
url = os.environ["REPO_URL"]

with open(path) as f:
    raw = f.read().strip() or "{}"
try:
    settings = json.loads(raw)
except json.JSONDecodeError as e:
    sys.exit(f"error: {path} is not valid JSON ({e})")

settings.setdefault("extraKnownMarketplaces", {})[marketplace] = {
    "source": {"source": "git", "url": url}
}
settings.setdefault("enabledPlugins", {})[f"{plugin}@{marketplace}"] = True

with open(path, "w") as f:
    json.dump(settings, f, indent=2)
    f.write("\n")
PY

cat <<EOF

Done. Commit the file so cloud sessions pick it up:

  git add $SETTINGS
  git commit -m "✨ Enable claude-tools dev-framework"
EOF
