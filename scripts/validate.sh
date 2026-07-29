#!/usr/bin/env bash
# Validate the marketplace catalog and every plugin in this repository.

set -euo pipefail

cd "$(dirname "$0")/.."

status=0

echo "→ checking JSON syntax"
while IFS= read -r file; do
  if python3 -c "import json,sys; json.load(open(sys.argv[1]))" "$file"; then
    echo "  ok   $file"
  else
    echo "  FAIL $file"
    status=1
  fi
done < <(find .claude-plugin -name '*.json' -not -path '*/node_modules/*')

# The marketplace entry lists every agent by name so claude.ai can show the inventory
# without cloning the repo. `agents` takes files, not a directory, so the list is manual —
# catch an agent added to the folder but never declared.
echo "→ checking agent declarations are in sync"
python3 - <<'PY' || status=1
import json, glob, os, sys

on_disk = sorted('./agents/' + os.path.basename(f) for f in glob.glob('agents/*.md'))
declared = json.load(open('.claude-plugin/marketplace.json'))['plugins'][0].get('agents', [])
missing, extra = set(on_disk) - set(declared), set(declared) - set(on_disk)
for m in sorted(missing):
    print(f"  FAIL {m} exists but is not declared in marketplace.json")
for e in sorted(extra):
    print(f"  FAIL {e} is declared but missing on disk")
if not missing and not extra:
    print(f"  ok   marketplace.json ({len(declared)} agents)")
sys.exit(1 if missing or extra else 0)
PY

# Claude Code resolves a skill by its folder name; a diverging frontmatter `name` only
# takes effect through other resolution paths, which makes it a trap worth flagging.
echo "→ checking skills"
for d in skills/*/; do
  [ -e "$d" ] || continue
  name=$(basename "$d")
  if [ ! -f "$d/SKILL.md" ]; then
    echo "  FAIL $name: no SKILL.md"; status=1; continue
  fi
  fm=$(sed -n '/^---$/,/^---$/p' "$d/SKILL.md" | sed -n 's/^name:[[:space:]]*//p' | head -1)
  if [ -n "$fm" ] && [ "$fm" != "$name" ]; then
    echo "  WARN $name: frontmatter name is '$fm'"
  else
    echo "  ok   $name"
  fi
done

# Not --strict: the missing `version` field is deliberate (see README, "Versioning")
# and --strict would turn that warning into a failure. Warnings still show up below.
if command -v claude >/dev/null 2>&1; then
  echo "→ claude plugin validate ."
  claude plugin validate . || status=1
else
  echo "→ claude CLI not found, skipping plugin validation"
fi

exit "$status"
