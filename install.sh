#!/usr/bin/env bash
# Install claude-tools into the current project's .claude/ directory.
#
#   ./install.sh              # latest release
#   ./install.sh v0.2.0       # a specific release
#
# Bootstrap from a project, without cloning this repository first:
#
#   gh api repos/qmachard/claude-tools/contents/install.sh \
#     -H "Accept: application/vnd.github.raw" | bash
#
# Files land in .claude/{agents,skills,commands,rules}. Commit them: cloud sessions
# read the repository clone, never your machine, so uncommitted files don't exist there.

set -euo pipefail

REPO="qmachard/claude-tools"
COMPONENTS=(agents skills commands rules)
MANIFEST=".claude/.claude-tools.json"

die() { echo "error: $*" >&2; exit 1; }
info() { echo "→ $*"; }

VERSION="${1:-}"

command -v gh >/dev/null 2>&1 || die "the GitHub CLI (gh) is required: https://cli.github.com"
gh auth status >/dev/null 2>&1 || die "not authenticated; run: gh auth login"
command -v python3 >/dev/null 2>&1 || die "python3 is required"

# --- resolve version ----------------------------------------------------------
if [ -z "$VERSION" ]; then
  VERSION=$(gh release view --repo "$REPO" --json tagName --jq .tagName 2>/dev/null) \
    || die "no release found in $REPO. Publish one, or pass a tag explicitly."
fi
info "installing $REPO $VERSION"

# --- download -----------------------------------------------------------------
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

gh release download "$VERSION" --repo "$REPO" --archive tar.gz --dir "$TMP" \
  || die "could not download release $VERSION"
tar -xzf "$TMP"/*.tar.gz -C "$TMP"
SRC=$(find "$TMP" -maxdepth 1 -type d -name '*claude-tools*' | head -1)
[ -n "$SRC" ] || die "unexpected archive layout"

# --- remove what a previous run installed -------------------------------------
# Only files this tool wrote are touched; anything you added by hand stays put.
if [ -f "$MANIFEST" ]; then
  info "removing files from the previous install"
  MANIFEST="$MANIFEST" python3 - <<'PY'
import json, os, shutil
manifest = json.load(open(os.environ["MANIFEST"]))
for path in manifest.get("files", []):
    if os.path.isdir(path):
        shutil.rmtree(path, ignore_errors=True)
    elif os.path.exists(path):
        os.remove(path)
PY
fi

# --- copy ---------------------------------------------------------------------
installed=()
for c in "${COMPONENTS[@]}"; do
  [ -d "$SRC/$c" ] || continue
  # A component dir holding nothing but .gitkeep has nothing to install.
  found=$(find "$SRC/$c" -mindepth 1 ! -name '.gitkeep' -print -quit)
  [ -n "$found" ] || continue

  mkdir -p ".claude/$c"
  for item in "$SRC/$c"/*; do
    [ -e "$item" ] || continue
    name=$(basename "$item")
    [ "$name" = ".gitkeep" ] && continue
    rm -rf ".claude/$c/$name"
    cp -R "$item" ".claude/$c/$name"
    installed+=(".claude/$c/$name")
  done
  info "installed $c"
done

[ ${#installed[@]} -gt 0 ] || die "nothing to install — is the release empty?"

# --- manifest -----------------------------------------------------------------
VERSION="$VERSION" REPO="$REPO" MANIFEST="$MANIFEST" \
python3 - "${installed[@]}" <<'PY'
import json, os, sys
json.dump(
    {"repo": os.environ["REPO"], "version": os.environ["VERSION"], "files": sys.argv[1:]},
    open(os.environ["MANIFEST"], "w"),
    indent=2,
)
open(os.environ["MANIFEST"], "a").write("\n")
PY

cat <<EOF

Installed ${#installed[@]} item(s) into .claude/ at $VERSION.

Commit them so cloud sessions pick them up:

  git add .claude && git commit -m "⬆️ Install claude-tools $VERSION"
EOF
