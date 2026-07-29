#!/usr/bin/env bash
# Validate the repository contents before a release.

set -euo pipefail

cd "$(dirname "$0")/.."

status=0

echo "→ checking agent frontmatter"
for f in agents/*.md; do
  [ -e "$f" ] || continue
  if python3 - "$f" <<'PY'
import re, sys
text = open(sys.argv[1]).read()
m = re.match(r"^---\n(.*?)\n---\n", text, re.S)
if not m:
    sys.exit("missing frontmatter block")
body = m.group(1)
for key in ("name", "description"):
    if not re.search(rf"^{key}:\s*\S", body, re.M):
        sys.exit(f"missing `{key}` in frontmatter")
PY
  then echo "  ok   $f"
  else echo "  FAIL $f"; status=1
  fi
done

echo "→ checking skills"
for d in skills/*/; do
  [ -e "$d" ] || continue
  name=$(basename "$d")
  if [ ! -f "$d/SKILL.md" ]; then
    echo "  FAIL $name: no SKILL.md"; status=1; continue
  fi
  # The folder name is what Claude Code uses; a diverging frontmatter `name` is
  # confusing at best, so flag it here rather than at install time.
  fm=$(sed -n '/^---$/,/^---$/p' "$d/SKILL.md" | sed -n 's/^name:[[:space:]]*//p' | head -1)
  if [ -n "$fm" ] && [ "$fm" != "$name" ]; then
    echo "  WARN $name: frontmatter name is '$fm'"
  else
    echo "  ok   $name"
  fi
done

echo "→ checking install.sh"
if bash -n install.sh; then echo "  ok   syntax"; else echo "  FAIL syntax"; status=1; fi

exit "$status"
