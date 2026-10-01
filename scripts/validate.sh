#!/usr/bin/env bash
# Validate repository contents and the installer.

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
for key in ("name", "description"):
    if not re.search(rf"^{key}:\s*\S", m.group(1), re.M):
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
  # Claude Code resolves a skill by folder name; a diverging frontmatter `name` only
  # applies through other resolution paths, which makes it a trap worth flagging.
  fm=$(sed -n '/^---$/,/^---$/p' "$d/SKILL.md" | sed -n 's/^name:[[:space:]]*//p' | head -1)
  if [ -n "$fm" ] && [ "$fm" != "$name" ]; then
    echo "  WARN $name: frontmatter name is '$fm'"
  else
    echo "  ok   $name"
  fi
done

echo "→ checking shared references"
# Skills install independently, so shared references are copied into each one.
ref=""
for f in skills/*/references/pr-description.md; do
  [ -e "$f" ] || continue
  if [ -z "$ref" ]; then ref="$f"; echo "  ok   $f"
  elif cmp -s "$ref" "$f"; then echo "  ok   $f"
  else echo "  FAIL $f differs from $ref"; status=1
  fi
done

echo "→ checking shell syntax"
for f in install.sh lib/tui.sh; do
  if sh -n "$f" 2>/dev/null; then echo "  ok   $f"; else echo "  FAIL $f"; status=1; fi
done

exit "$status"
