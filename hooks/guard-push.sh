#!/bin/sh
# claude-tools: event=PreToolUse matcher=Bash
# Block `git push` to main/master.
#
# Exit 2 blocks the call and hands stderr back to Claude. Anything else lets it run,
# so a parse miss fails open: this guards against slips, it is not a sandbox.
#
# POSIX sh + sed/awk only, so it runs wherever the installer does.

cmd=$(sed -nE 's/.*"command"[[:space:]]*:[[:space:]]*"(([^"\\]|\\.)*)".*/\1/p' | head -1)
[ -n "$cmd" ] || exit 0
case "$cmd" in *push*) ;; *) exit 0 ;; esac

# Prints "explicit" when a push names main/master (or pushes every branch), "implicit"
# when it pushes the current branch, nothing when there is no push at all.
verdict=$(printf '%s\n' "$cmd" | awk -v q="'" '
{
  gsub(/\\n/, "\n"); gsub(/&&|\|\||;|\|/, "\n")
  n = split($0, segs, "\n")
  for (i = 1; i <= n; i++) {
    m = split(segs[i], t, /[ \t]+/)
    g = 0; p = 0
    for (j = 1; j <= m; j++) if (t[j] == "git") { g = j; break }
    if (!g) continue
    for (j = g + 1; j <= m; j++) if (t[j] == "push") { p = j; break }
    if (!p) continue
    args = 0
    for (j = p + 1; j <= m; j++) {
      a = t[j]; gsub(/\\"/, "", a); gsub(q, "", a)
      if (a == "") continue
      if (a == "--all" || a == "--mirror") { print "explicit"; exit }
      if (a ~ /^-/) continue
      args++
      if (args < 2) continue
      ref = a; sub(/^\+/, "", ref); sub(/^.*:/, "", ref); sub(/^refs\/heads\//, "", ref)
      if (ref == "main" || ref == "master") { print "explicit"; exit }
      if (ref == "HEAD") { print "implicit"; exit }
    }
    if (args <= 1) { print "implicit"; exit }
  }
}')

block() {
  echo "Blocked by claude-tools guard-push: $1. Pushing to main/master is the user's call — stop and tell them; do not retry another way." >&2
  exit 2
}

case "$verdict" in
  explicit) block "this command pushes to main/master" ;;
  implicit)
    branch=$(git branch --show-current 2>/dev/null || true)
    case "$branch" in main|master) block "the current branch is $branch" ;; esac ;;
esac
exit 0
