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

echo "→ checking skill dependencies"
# The installer pulls these in by folder name, so each one must exist.
for f in skills/*/SKILL.md; do
  reqs=$(sed -n 's/^# claude-tools:.*requires=\([^ ]*\).*/\1/p' "$f" | tr ',' ' ')
  [ -n "$reqs" ] || continue
  for r in $reqs; do
    if [ -f "skills/$r/SKILL.md" ]; then echo "  ok   $(basename "$(dirname "$f")") → $r"
    else echo "  FAIL $(basename "$(dirname "$f")") requires missing skill '$r'"; status=1
    fi
  done
done

echo "→ checking rules"
for f in rules/*.md; do
  [ -e "$f" ] || continue
  if grep -q '^# ' "$f"; then echo "  ok   $f"; else echo "  FAIL $f: no '# ' title"; status=1; fi
done

echo "→ checking hooks"
for f in hooks/*.sh; do
  [ -e "$f" ] || continue
  # The installer reads event and matcher from this header to register the hook.
  if ! grep -q '^# claude-tools:.*event=' "$f"; then
    echo "  FAIL $f: no '# claude-tools: event=...' header"; status=1
  elif ! sh -n "$f" 2>/dev/null; then
    echo "  FAIL $f: syntax"; status=1
  else
    echo "  ok   $f"
  fi
done

echo "→ testing guard-push"
# expected exit code | branch | command
guard_cases='2|feature|git push origin main
2|feature|git push origin HEAD:main
2|feature|git push origin +master
2|feature|git push --all
2|feature|git status && git push origin refs/heads/main
0|feature|git push -u origin feature
0|feature|git push
0|feature|git push --force-with-lease origin feature
0|feature|git push origin feature-main
0|feature|git commit -m \"push to main\"
2|main|git push
2|main|git push origin HEAD
0|main|git push -u origin feature'
guard_repo=$(mktemp -d)
git -C "$guard_repo" init -q
guard_fail=0
while IFS='|' read -r want branch cmd; do
  git -C "$guard_repo" symbolic-ref HEAD "refs/heads/$branch"
  got=0
  printf '{"tool_name":"Bash","tool_input":{"command":"%s"}}' "$cmd" \
    | (cd "$guard_repo" && sh "$OLDPWD/hooks/guard-push.sh") 2>/dev/null || got=$?
  if [ "$got" != "$want" ]; then
    echo "  FAIL [$branch] $cmd → exit $got, expected $want"; guard_fail=1
  fi
done <<EOF
$guard_cases
EOF
rm -rf "$guard_repo"
if [ "$guard_fail" = 0 ]; then echo "  ok   $(echo "$guard_cases" | wc -l | tr -d ' ') cases"; else status=1; fi

echo "→ checking plugin manifests"
for f in .claude-plugin/plugin.json .claude-plugin/marketplace.json hooks/hooks.json; do
  if python3 -c 'import json,sys; json.load(open(sys.argv[1]))' "$f" 2>/dev/null; then echo "  ok   $f"
  else echo "  FAIL $f: missing or invalid JSON"; status=1
  fi
done
if [ -d bin ]; then echo "  FAIL bin/: claude.ai rejects a plugin with a top-level bin/"; status=1; fi

echo "→ checking shell syntax"
for f in install.sh lib/tui.sh scripts/session-rules.sh; do
  if sh -n "$f" 2>/dev/null; then echo "  ok   $f"; else echo "  FAIL $f"; status=1; fi
done

exit "$status"
