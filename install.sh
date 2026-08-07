#!/bin/sh
# Install claude-tools agents and skills into a Claude Code directory.
#
#   gh api repos/qmachard/claude-tools/contents/install.sh \
#     -H "Accept: application/vnd.github.raw" | sh
#
# Interactive by default: pick a scope, then tick the agents and skills you want.
# Pass flags to skip the questions entirely — see --help.
#
# POSIX sh on purpose: runs under sh, bash, dash and ash alike.

set -eu

REPO="qmachard/claude-tools"
REF="main"
MANIFEST_NAME=".claude-tools.json"

SCOPE=""
WANT_AGENTS=""
WANT_SKILLS=""
INTERACTIVE=1
FORCE=0
PRUNE=0

die() { echo "error: $*" >&2; exit 1; }
info() { echo "→ $*"; }

usage() {
  cat <<'EOF'
Usage: install.sh [options]

  --scope project|global   where to install (default: ask, then project)
  --agents <sel>           all | none | comma-separated names
  --skills <sel>           all | none | comma-separated names
  --all                    everything, no questions asked
  --ref <ref>              branch or tag to install from (default: main)
  --prune                  also remove what a previous run installed but this one didn't pick
  --force                  overwrite files this installer doesn't track
  -h, --help               this message

Scopes:
  project   ./.claude      committed with the repo, so cloud sessions see it
  global    ~/.claude      this machine only
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    --scope) SCOPE="${2:-}"; shift 2 ;;
    --agents) WANT_AGENTS="${2:-}"; INTERACTIVE=0; shift 2 ;;
    --skills) WANT_SKILLS="${2:-}"; INTERACTIVE=0; shift 2 ;;
    --all) WANT_AGENTS="all"; WANT_SKILLS="all"; INTERACTIVE=0; shift ;;
    --ref) REF="${2:-}"; shift 2 ;;
    --prune) PRUNE=1; shift ;;
    --force) FORCE=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) die "unknown option: $1 (try --help)" ;;
  esac
done

# A piped script owns stdin, so anything interactive must go through the terminal.
HAS_TTY=1
if [ ! -e /dev/tty ] || ! (: < /dev/tty) 2>/dev/null; then
  HAS_TTY=0
  INTERACTIVE=0
fi

ask() {
  printf '%s' "$1" > /dev/tty
  read -r _reply < /dev/tty || _reply=""
  [ -n "$_reply" ] || _reply="$2"
  echo "$_reply"
}

# --- fetch --------------------------------------------------------------------
command -v gh >/dev/null 2>&1 || die "the GitHub CLI (gh) is required: https://cli.github.com"
gh auth status >/dev/null 2>&1 || die "not authenticated; run: gh auth login"

TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT INT TERM

info "fetching $REPO@$REF"
gh api "repos/$REPO/tarball/$REF" > "$TMP/src.tar.gz" 2>/dev/null \
  || die "could not download $REPO@$REF — check the ref and your access"
tar -xzf "$TMP/src.tar.gz" -C "$TMP"
SRC=$(find "$TMP" -maxdepth 1 -type d -name '*claude-tools*' | head -1)
[ -n "$SRC" ] || die "unexpected archive layout"

# The TUI lives in the archive, so a piped one-liner still gets it.
TUI=0
if [ -f "$SRC/lib/tui.sh" ]; then
  . "$SRC/lib/tui.sh"
  if [ "$INTERACTIVE" = 1 ] && tui_available; then TUI=1; fi
fi

# --- what is on offer ---------------------------------------------------------
AGENTS=$(cd "$SRC/agents" 2>/dev/null && ls -1 *.md 2>/dev/null | sed 's/\.md$//' || true)
SKILLS=$(cd "$SRC/skills" 2>/dev/null && for d in */; do [ -f "$d/SKILL.md" ] && basename "$d"; done || true)
[ -n "$AGENTS$SKILLS" ] || die "nothing to install in $REPO@$REF"

# Expand "1,3-5" / "all" / "none" / names against a newline-separated list.
resolve() {
  _list="$1"; _sel="$2"
  case "$_sel" in
    all|a|A|ALL) echo "$_list"; return 0 ;;
    none|n|N|NONE|"") return 0 ;;
  esac
  _total=$(echo "$_list" | grep -c .)
  echo "$_sel" | tr ',' '\n' | while read -r part; do
    part=$(echo "$part" | tr -d ' ')
    [ -n "$part" ] || continue
    # Order matters: names contain hyphens too (team-pm), so a range is only a range
    # when nothing but digits and a hyphen is present.
    case "$part" in
      *[!0-9]*)
        case "$part" in
          *[!0-9-]*)
            if echo "$_list" | grep -qx "$part"; then echo "$part"; else echo "__BAD__:$part"; fi ;;
          *-*)
            _a=${part%-*}; _b=${part#*-}
            if [ -z "$_a" ] || [ -z "$_b" ]; then echo "__BAD__:$part"; continue; fi
            _i=$_a
            while [ "$_i" -le "$_b" ]; do
              [ "$_i" -ge 1 ] && [ "$_i" -le "$_total" ] && echo "$_list" | sed -n "${_i}p"
              _i=$((_i + 1))
            done ;;
          *) echo "__BAD__:$part" ;;
        esac ;;
      *)
        if [ "$part" -ge 1 ] && [ "$part" -le "$_total" ]; then
          echo "$_list" | sed -n "${part}p"
        else echo "__BAD__:$part"; fi ;;
    esac
  done
}

# Numbered prompt, used when the terminal can't do raw mode.
choose_plain() {
  _label="$1"; _list="$2"
  [ -n "$_list" ] || return 0
  { echo ""; echo "  $_label"; echo "$_list" | nl -w4 -s') '; } > /dev/tty
  while :; do
    _sel=$(ask "  select [all / none / e.g. 1,3-5] (default: all): " "all")
    _out=$(resolve "$_list" "$_sel")
    _bad=$(echo "$_out" | sed -n 's/^__BAD__://p')
    if [ -n "$_bad" ]; then
      echo "  ignoring unknown entries: $(echo "$_bad" | tr '\n' ' ')" > /dev/tty
      _out=$(echo "$_out" | grep -v '^__BAD__:' || true)
    fi
    echo "$_out" | grep -q . && { echo "$_out"; return 0; }
    case "$_sel" in none|n|N|NONE) return 0 ;; esac
    echo "  nothing selected — pick at least one, or 'none' to skip" > /dev/tty
  done
}

# --- onboarding ---------------------------------------------------------------
if [ "$INTERACTIVE" = 1 ]; then
  echo "" > /dev/tty
  if [ -z "$SCOPE" ]; then
    if [ "$TUI" = 1 ]; then
      _pick=$(tui_menu "Install where?" "project   ./.claude      committed — cloud sessions see it
global    ~/.claude      this machine only") || die "cancelled"
      case "$_pick" in global*) SCOPE="global" ;; *) SCOPE="project" ;; esac
    else
      { echo "  Install where?"; echo "   1) project  ./.claude"; echo "   2) global   ~/.claude"; } > /dev/tty
      case "$(ask "  choice [1-2] (default: 1): " "1")" in
        2|global) SCOPE="global" ;; *) SCOPE="project" ;;
      esac
    fi
    echo "" > /dev/tty
  fi

  if [ "$TUI" = 1 ]; then
    PICK_AGENTS=$(tui_checkbox "Agents" "$AGENTS" 1) || die "cancelled"
    echo "" > /dev/tty
    PICK_SKILLS=$(tui_checkbox "Skills" "$SKILLS" 1) || die "cancelled"
  else
    PICK_AGENTS=$(choose_plain "Agents:" "$AGENTS")
    PICK_SKILLS=$(choose_plain "Skills:" "$SKILLS")
  fi
else
  [ -n "$SCOPE" ] || SCOPE="project"
  PICK_AGENTS=$(resolve "$AGENTS" "${WANT_AGENTS:-all}" | grep -v '^__BAD__:' || true)
  PICK_SKILLS=$(resolve "$SKILLS" "${WANT_SKILLS:-all}" | grep -v '^__BAD__:' || true)
fi

case "$SCOPE" in
  project) DEST=".claude" ;;
  global) DEST="$HOME/.claude" ;;
  *) die "invalid scope: $SCOPE (expected 'project' or 'global')" ;;
esac

echo "$PICK_AGENTS$PICK_SKILLS" | grep -q . || die "nothing selected"

# --- collisions ---------------------------------------------------------------
# Never clobber something this installer didn't put there. In a global install those
# are often symlinks into another checkout, and replacing them silently loses work.
MANIFEST="$DEST/$MANIFEST_NAME"
TRACKED=""
[ -f "$MANIFEST" ] && TRACKED=$(sed -n 's/^ *"\(.*\)",*$/\1/p' "$MANIFEST" 2>/dev/null || true)

collisions=""
for a in $PICK_AGENTS; do
  t="$DEST/agents/$a.md"
  { [ -e "$t" ] || [ -L "$t" ]; } || continue
  echo "$TRACKED" | grep -qxF "$t" || collisions="$collisions$t
"
done
for s in $PICK_SKILLS; do
  t="$DEST/skills/$s"
  { [ -e "$t" ] || [ -L "$t" ]; } || continue
  echo "$TRACKED" | grep -qxF "$t" || collisions="$collisions$t
"
done

if [ -n "$collisions" ] && [ "$FORCE" = 0 ]; then
  if [ "$INTERACTIVE" = 1 ]; then
    { echo ""
      echo "  These exist already and weren't installed by this script:"
      echo "$collisions" | grep . | sed 's/^/    /'
    } > /dev/tty
    case "$(ask "  overwrite them? [y/N]: " "N")" in
      y|Y|yes|YES) ;;
      *) die "aborted" ;;
    esac
  else
    echo "error: refusing to overwrite files this installer doesn't track:" >&2
    echo "$collisions" | grep . | sed 's/^/  /' >&2
    echo "re-run with --force to overwrite" >&2
    exit 1
  fi
fi

# --- prune ---------------------------------------------------------------------
# Installing is additive: a run that picks two skills replaces those two and leaves
# everything else alone. --prune restores the sync behaviour, dropping whatever a
# previous run installed and this one didn't select.
if [ "$PRUNE" = 1 ] && [ -n "$TRACKED" ]; then
  info "pruning entries the current selection doesn't cover"
  echo "$TRACKED" | while IFS= read -r p; do
    [ -n "$p" ] || continue
    case "$p" in
      .claude/*|"$HOME"/.claude/*) ;;
      *) continue ;;
    esac
    _keep=0
    for a in $PICK_AGENTS; do
      if [ "$p" = "$DEST/agents/$a.md" ]; then _keep=1; fi
    done
    for s in $PICK_SKILLS; do
      if [ "$p" = "$DEST/skills/$s" ]; then _keep=1; fi
    done
    [ "$_keep" = 1 ] || rm -rf "$p"
  done
fi

# --- install ------------------------------------------------------------------
installed=""
if echo "$PICK_AGENTS" | grep -q .; then
  mkdir -p "$DEST/agents"
  for a in $PICK_AGENTS; do
    rm -rf "$DEST/agents/$a.md"
    cp "$SRC/agents/$a.md" "$DEST/agents/$a.md"
    installed="$installed$DEST/agents/$a.md
"
  done
  info "installed $(echo "$PICK_AGENTS" | grep -c .) agent(s)"
fi
if echo "$PICK_SKILLS" | grep -q .; then
  mkdir -p "$DEST/skills"
  for s in $PICK_SKILLS; do
    rm -rf "$DEST/skills/$s"
    cp -R "$SRC/skills/$s" "$DEST/skills/$s"
    installed="$installed$DEST/skills/$s
"
  done
  info "installed $(echo "$PICK_SKILLS" | grep -c .) skill(s)"
fi

# --- manifest -----------------------------------------------------------------
# Carry over what earlier runs installed and left on disk, so a partial re-run keeps
# tracking it — untracked entries would otherwise trip the collision guard next time.
kept=$(echo "$TRACKED" | while IFS= read -r p; do
  [ -n "$p" ] || continue
  if [ -e "$p" ] || [ -L "$p" ]; then echo "$p"; fi
done)
all_files=$(printf '%s\n%s\n' "$installed" "$kept" | grep . | sort -u || true)

{
  echo "{"
  echo "  \"repo\": \"$REPO\","
  echo "  \"ref\": \"$REF\","
  echo "  \"scope\": \"$SCOPE\","
  echo "  \"files\": ["
  echo "$all_files" | grep . | sed 's/.*/    "&",/' | sed '$ s/,$//'
  echo "  ]"
  echo "}"
} > "$MANIFEST"

echo ""
echo "Done — installed into $DEST"
if [ "$SCOPE" = "project" ]; then
  cat <<'EOF'

Commit it, so remote (cloud) sessions get it too:

  git add .claude && git commit -m "⬆️ Install claude-tools"
EOF
else
  echo "Restart Claude Code to pick it up."
fi
