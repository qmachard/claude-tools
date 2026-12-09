#!/bin/sh
# Plugins cannot ship .claude/rules/, so the plugin prints them at session start; stdout becomes context.
# A rule the project or the user already installs as a file is skipped, so it never loads twice.

root=${CLAUDE_PLUGIN_ROOT:-$(cd "$(dirname "$0")/.." && pwd)}
for f in "$root"/rules/*.md; do
  [ -f "$f" ] || continue
  n=$(basename "$f")
  [ -f "${CLAUDE_PROJECT_DIR:-.}/.claude/rules/$n" ] && continue
  [ -f "$HOME/.claude/rules/$n" ] && continue
  cat "$f"
  echo
done
exit 0
