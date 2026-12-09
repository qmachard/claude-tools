#!/bin/sh
# Install claude-tools agents, skills, rules and hooks into a Claude Code directory.
#
#   gh api repos/qmachard/claude-tools/contents/install.sh \
#     -H "Accept: application/vnd.github.raw" | sh
#
# Interactive by default: pick a scope, then tick what you want.
# Pass flags to skip the questions entirely — see --help.
#
# POSIX sh on purpose: runs under sh, bash, dash and ash alike.

set -eu

REPO="qmachard/claude-tools"
REF="main"
MANIFEST_NAME=".claude-tools.json"

SCOPE=""
SOURCE=""
WANT_AGENTS=""
WANT_SKILLS=""
WANT_RULES=""
WANT_HOOKS=""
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
  --rules <sel>            all | none | comma-separated names
  --hooks <sel>            all | none | comma-separated names
  --all                    everything, no questions asked
  --ref <ref>              branch or tag to install from (default: main)
  --source <dir>           install from a local checkout instead of GitHub (no gh needed)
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
    --rules) WANT_RULES="${2:-}"; INTERACTIVE=0; shift 2 ;;
    --hooks) WANT_HOOKS="${2:-}"; INTERACTIVE=0; shift 2 ;;
    --all) WANT_AGENTS="all"; WANT_SKILLS="all"; WANT_RULES="all"; WANT_HOOKS="all"; INTERACTIVE=0; shift ;;
    --ref) REF="${2:-}"; shift 2 ;;
    --source) SOURCE="${2:-}"; shift 2 ;;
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
# --source skips GitHub: a cloud setup script has the checkout but no gh credentials.
if [ -n "$SOURCE" ]; then
  [ -d "$SOURCE/skills" ] || die "$SOURCE is not a claude-tools checkout"
  SRC=$(cd "$SOURCE" && pwd)
  REF="local:$(git -C "$SRC" rev-parse --short HEAD 2>/dev/null || echo unknown)"
  info "installing from $SRC"
else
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
fi

# The TUI lives in the archive, so a piped one-liner still gets it.
TUI=0
if [ -f "$SRC/lib/tui.sh" ]; then
  . "$SRC/lib/tui.sh"
  if [ "$INTERACTIVE" = 1 ] && tui_available; then TUI=1; fi
fi

# --- what is on offer ---------------------------------------------------------
AGENTS=$(cd "$SRC/agents" 2>/dev/null && ls -1 *.md 2>/dev/null | sed 's/\.md$//' || true)
SKILLS=$(cd "$SRC/skills" 2>/dev/null && for d in */; do [ -f "$d/SKILL.md" ] && basename "$d"; done || true)
RULES=$(cd "$SRC/rules" 2>/dev/null && ls -1 *.md 2>/dev/null | sed 's/\.md$//' || true)
HOOKS=$(cd "$SRC/hooks" 2>/dev/null && ls -1 *.sh 2>/dev/null | sed 's/\.sh$//' || true)
[ -n "$AGENTS$SKILLS$RULES$HOOKS" ] || die "nothing to install in $REPO@$REF"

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
    echo "" > /dev/tty
    PICK_RULES=$(tui_checkbox "Rules" "$RULES" 1) || die "cancelled"
    echo "" > /dev/tty
    PICK_HOOKS=$(tui_checkbox "Hooks" "$HOOKS" 1) || die "cancelled"
  else
    PICK_AGENTS=$(choose_plain "Agents:" "$AGENTS")
    PICK_SKILLS=$(choose_plain "Skills:" "$SKILLS")
    PICK_RULES=$(choose_plain "Rules:" "$RULES")
    PICK_HOOKS=$(choose_plain "Hooks:" "$HOOKS")
  fi
else
  [ -n "$SCOPE" ] || SCOPE="project"
  PICK_AGENTS=$(resolve "$AGENTS" "${WANT_AGENTS:-all}" | grep -v '^__BAD__:' || true)
  PICK_SKILLS=$(resolve "$SKILLS" "${WANT_SKILLS:-all}" | grep -v '^__BAD__:' || true)
  PICK_RULES=$(resolve "$RULES" "${WANT_RULES:-all}" | grep -v '^__BAD__:' || true)
  PICK_HOOKS=$(resolve "$HOOKS" "${WANT_HOOKS:-all}" | grep -v '^__BAD__:' || true)
fi

# HOOK_ROOT goes into settings.json unexpanded, so the same entry works from every
# clone and every machine.
case "$SCOPE" in
  project) DEST=".claude"; HOOK_ROOT='$CLAUDE_PROJECT_DIR/.claude' ;;
  global) DEST="$HOME/.claude"; HOOK_ROOT='$HOME/.claude' ;;
  *) die "invalid scope: $SCOPE (expected 'project' or 'global')" ;;
esac

echo "$PICK_AGENTS$PICK_SKILLS$PICK_RULES$PICK_HOOKS" | grep -q . || die "nothing selected"

# --- skill dependencies -------------------------------------------------------
# Workflows invoke atomic skills; a `# claude-tools: requires=a,b` line in a skill's
# frontmatter pulls those in, transitively, so a workflow never lands without them.
skill_requires() {
  sed -n 's/^# claude-tools:.*requires=\([^ ]*\).*/\1/p' "$SRC/skills/$1/SKILL.md" | tr ',' ' '
}
_added=""
_changed=1
while [ "$_changed" = 1 ]; do
  _changed=0
  for s in $PICK_SKILLS; do
    for r in $(skill_requires "$s"); do
      echo "$PICK_SKILLS" | grep -qx "$r" && continue
      [ -f "$SRC/skills/$r/SKILL.md" ] || die "skill $s requires $r, which isn't in $REPO@$REF"
      PICK_SKILLS=$(printf '%s\n%s' "$PICK_SKILLS" "$r")
      _added="$_added $r"
      _changed=1
    done
  done
done
[ -z "$_added" ] || info "adding required skill(s):$_added"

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
for r in $PICK_RULES; do
  t="$DEST/rules/$r.md"
  { [ -e "$t" ] || [ -L "$t" ]; } || continue
  echo "$TRACKED" | grep -qxF "$t" || collisions="$collisions$t
"
done
for h in $PICK_HOOKS; do
  t="$DEST/hooks/$h.sh"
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

# --- hook registration --------------------------------------------------------
# A hook script does nothing until settings.json points at it. Each script declares
# its own event and matcher on a `# claude-tools:` header line.
SETTINGS="$DEST/settings.json"
MANUAL_HOOKS=""

hook_meta() { # <script> <key>
  sed -n "s/^# claude-tools:.*$2=\([^ ]*\).*/\1/p" "$1" | head -1
}

hook_command() { echo "sh \"$HOOK_ROOT/hooks/$1.sh\""; }

# settings_hook add|remove <event> <matcher> <command>
# Merges into an existing settings.json with python3; without it, only a missing file
# can be written. Returns 1 when the user has to edit the file by hand.
settings_hook() {
  if command -v python3 >/dev/null 2>&1; then
    python3 -c '
import json, os, sys
path, action, event, matcher, command = sys.argv[1:6]
data = {}
if os.path.exists(path):
    with open(path) as f:
        data = json.load(f)
hooks = data.setdefault("hooks", {})
groups = hooks.setdefault(event, [])
for g in groups:
    g["hooks"] = [h for h in g.get("hooks", []) if h.get("command") != command]
groups[:] = [g for g in groups if g.get("hooks")]
if action == "add":
    groups.append({"matcher": matcher, "hooks": [{"type": "command", "command": command}]})
if not groups:
    del hooks[event]
if not hooks:
    del data["hooks"]
with open(path, "w") as f:
    json.dump(data, f, indent=2)
    f.write("\n")
' "$SETTINGS" "$@"
  elif [ "$1" = add ] && [ -f "$SETTINGS" ] && grep -qF "$HOOK_ROOT/hooks/" "$SETTINGS" \
    && grep -qF "$(basename "$(echo "$4" | sed 's/"//g')")" "$SETTINGS"; then
    return 0
  elif [ "$1" = add ] && [ ! -e "$SETTINGS" ]; then
    _c=$(echo "$4" | sed 's/"/\\"/g')
    printf '{\n  "hooks": {\n    "%s": [\n      {\n        "matcher": "%s",\n        "hooks": [{ "type": "command", "command": "%s" }]\n      }\n    ]\n  }\n}\n' \
      "$2" "$3" "$_c" > "$SETTINGS"
  else
    return 1
  fi
}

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
    for r in $PICK_RULES; do
      if [ "$p" = "$DEST/rules/$r.md" ]; then _keep=1; fi
    done
    for h in $PICK_HOOKS; do
      if [ "$p" = "$DEST/hooks/$h.sh" ]; then _keep=1; fi
    done
    [ "$_keep" = 1 ] && continue
    case "$p" in
      "$DEST"/hooks/*.sh)
        if [ -f "$p" ]; then
          _h=$(basename "$p" .sh)
          settings_hook remove "$(hook_meta "$p" event)" "$(hook_meta "$p" matcher)" "$(hook_command "$_h")" \
            || echo "  remove the $_h hook from $SETTINGS by hand" >&2
        fi ;;
    esac
    rm -rf "$p"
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
if echo "$PICK_RULES" | grep -q .; then
  mkdir -p "$DEST/rules"
  for r in $PICK_RULES; do
    rm -rf "$DEST/rules/$r.md"
    cp "$SRC/rules/$r.md" "$DEST/rules/$r.md"
    installed="$installed$DEST/rules/$r.md
"
  done
  info "installed $(echo "$PICK_RULES" | grep -c .) rule(s)"
fi
if echo "$PICK_HOOKS" | grep -q .; then
  mkdir -p "$DEST/hooks"
  for h in $PICK_HOOKS; do
    _event=$(hook_meta "$SRC/hooks/$h.sh" event)
    _matcher=$(hook_meta "$SRC/hooks/$h.sh" matcher)
    [ -n "$_event" ] || die "hooks/$h.sh has no '# claude-tools: event=...' header"
    rm -rf "$DEST/hooks/$h.sh"
    cp "$SRC/hooks/$h.sh" "$DEST/hooks/$h.sh"
    chmod +x "$DEST/hooks/$h.sh"
    installed="$installed$DEST/hooks/$h.sh
"
    settings_hook add "$_event" "$_matcher" "$(hook_command "$h")" \
      || MANUAL_HOOKS="$MANUAL_HOOKS$h|$_event|$_matcher
"
  done
  info "installed $(echo "$PICK_HOOKS" | grep -c .) hook(s)"
fi

# Skills lean on the shared rules for language, concision and interactive stops.
if echo "$PICK_SKILLS" | grep -q . && [ ! -d "$DEST/rules" ]; then
  echo "warning: skills installed without rules/ — they rely on it for language, concision and interactive stops" >&2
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

if [ -n "$MANUAL_HOOKS" ]; then
  echo ""
  echo "Couldn't edit $SETTINGS without python3. Register these hooks there by hand:"
  echo "$MANUAL_HOOKS" | grep . | while IFS='|' read -r _h _e _m; do
    echo "  $_e  matcher: $_m  command: $(hook_command "$_h")"
  done
fi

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
