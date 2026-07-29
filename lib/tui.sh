# Interactive terminal helpers: a single-choice menu and a multi-select checkbox list.
#
# Everything is drawn on /dev/tty, never stdout, so a caller can capture the selection
# with $(...) while the UI stays visible. That matters here because the installer is
# usually run through a pipe, which already owns stdin.
#
# POSIX sh. Falls back to a plain numbered prompt when raw terminal mode isn't available.

TTY_STATE=""
STTY_OPT=""

tui_available() {
  [ -e /dev/tty ] || return 1
  (: < /dev/tty) 2>/dev/null || return 1
  # BSD/macOS uses -f, GNU/Linux uses -F.
  if stty -f /dev/tty -g >/dev/null 2>&1; then STTY_OPT="-f"
  elif stty -F /dev/tty -g >/dev/null 2>&1; then STTY_OPT="-F"
  else return 1
  fi
  command -v od >/dev/null 2>&1 || return 1
  return 0
}

tui_raw() {
  TTY_STATE=$(stty $STTY_OPT /dev/tty -g 2>/dev/null || true)
  stty $STTY_OPT /dev/tty raw -echo 2>/dev/null || return 1
  printf '\033[?25l' > /dev/tty   # hide cursor
}

tui_restore() {
  printf '\033[?25h' > /dev/tty 2>/dev/null || true
  [ -n "$TTY_STATE" ] && stty $STTY_OPT /dev/tty "$TTY_STATE" 2>/dev/null || true
  TTY_STATE=""
}

# Read one keypress, mapping escape sequences to names.
tui_key() {
  _c=$(dd if=/dev/tty bs=1 count=1 2>/dev/null | od -An -tu1 | tr -d ' \n')
  case "$_c" in
    27)
      _c2=$(dd if=/dev/tty bs=1 count=1 2>/dev/null | od -An -tu1 | tr -d ' \n')
      [ "$_c2" = "91" ] || { echo ESC; return; }
      _c3=$(dd if=/dev/tty bs=1 count=1 2>/dev/null | od -An -tu1 | tr -d ' \n')
      case "$_c3" in
        65) echo UP ;; 66) echo DOWN ;; 67) echo RIGHT ;; 68) echo LEFT ;;
        *) echo OTHER ;;
      esac ;;
    32) echo SPACE ;;
    10|13) echo ENTER ;;
    3) echo CTRLC ;;
    97) echo a ;; 110) echo n ;; 113) echo q ;;
    106) echo DOWN ;;  # j
    107) echo UP ;;    # k
    "") echo EOF ;;
    *) echo OTHER ;;
  esac
}

_tui_count() { echo "$1" | grep -c . ; }
_tui_nth() { echo "$1" | sed -n "$2p" ; }

# tui_checkbox <title> <items> [preselect_all]
# Items are newline-separated. Prints the selected ones on stdout.
tui_checkbox() {
  _title="$1"; _items="$2"; _preselect="${3:-1}"
  _n=$(_tui_count "$_items")
  [ "$_n" -gt 0 ] || return 0

  # Checked state as a string of 0/1, one per item.
  _state=""
  _i=1
  while [ "$_i" -le "$_n" ]; do
    if [ "$_preselect" = "1" ]; then _state="${_state}1"; else _state="${_state}0"; fi
    _i=$((_i + 1))
  done
  _cursor=1

  tui_raw || return 1
  # shellcheck disable=SC2064
  trap 'tui_restore' INT TERM

  _first=1
  while :; do
    [ "$_first" = 1 ] || printf '\033[%dA' "$((_n + 2))" > /dev/tty
    _first=0

    printf '\r\033[K  %s\r\n' "$_title" > /dev/tty
    printf '\r\033[K  \033[2m↑↓ move · space toggle · a all · n none · enter confirm\033[0m\r\n' > /dev/tty
    _i=1
    while [ "$_i" -le "$_n" ]; do
      _label=$(_tui_nth "$_items" "$_i")
      _mark=" "
      case "$_state" in *?) ;; esac
      _bit=$(printf '%s' "$_state" | cut -c"$_i")
      [ "$_bit" = "1" ] && _mark="x"
      if [ "$_i" = "$_cursor" ]; then
        printf '\r\033[K  \033[36m❯\033[0m [%s] \033[1m%s\033[0m\r\n' "$_mark" "$_label" > /dev/tty
      else
        printf '\r\033[K    [%s] %s\r\n' "$_mark" "$_label" > /dev/tty
      fi
      _i=$((_i + 1))
    done

    case "$(tui_key)" in
      UP) [ "$_cursor" -gt 1 ] && _cursor=$((_cursor - 1)) || _cursor=$_n ;;
      DOWN) [ "$_cursor" -lt "$_n" ] && _cursor=$((_cursor + 1)) || _cursor=1 ;;
      SPACE)
        _bit=$(printf '%s' "$_state" | cut -c"$_cursor")
        [ "$_bit" = "1" ] && _new=0 || _new=1
        _pre=""; _post=""
        [ "$_cursor" -gt 1 ] && _pre=$(printf '%s' "$_state" | cut -c1-$((_cursor - 1)))
        [ "$_cursor" -lt "$_n" ] && _post=$(printf '%s' "$_state" | cut -c$((_cursor + 1))-)
        _state="${_pre}${_new}${_post}" ;;
      a) _state=$(printf '%s' "$_state" | tr '0' '1') ;;
      n) _state=$(printf '%s' "$_state" | tr '1' '0') ;;
      ENTER) break ;;
      CTRLC|q) tui_restore; trap - INT TERM; return 130 ;;
      EOF) break ;;
      *) ;;
    esac
  done

  tui_restore
  trap - INT TERM

  _i=1
  while [ "$_i" -le "$_n" ]; do
    if [ "$(printf '%s' "$_state" | cut -c"$_i")" = "1" ]; then
      _tui_nth "$_items" "$_i"
    fi
    _i=$((_i + 1))
  done
}

# tui_menu <title> <items> — single choice. Prints the chosen item on stdout.
tui_menu() {
  _title="$1"; _items="$2"
  _n=$(_tui_count "$_items")
  [ "$_n" -gt 0 ] || return 0
  _cursor=1

  tui_raw || return 1
  trap 'tui_restore' INT TERM

  _first=1
  while :; do
    [ "$_first" = 1 ] || printf '\033[%dA' "$((_n + 2))" > /dev/tty
    _first=0

    printf '\r\033[K  %s\r\n' "$_title" > /dev/tty
    printf '\r\033[K  \033[2m↑↓ move · enter confirm\033[0m\r\n' > /dev/tty
    _i=1
    while [ "$_i" -le "$_n" ]; do
      _label=$(_tui_nth "$_items" "$_i")
      if [ "$_i" = "$_cursor" ]; then
        printf '\r\033[K  \033[36m❯\033[0m \033[1m%s\033[0m\r\n' "$_label" > /dev/tty
      else
        printf '\r\033[K    %s\r\n' "$_label" > /dev/tty
      fi
      _i=$((_i + 1))
    done

    case "$(tui_key)" in
      UP) [ "$_cursor" -gt 1 ] && _cursor=$((_cursor - 1)) || _cursor=$_n ;;
      DOWN) [ "$_cursor" -lt "$_n" ] && _cursor=$((_cursor + 1)) || _cursor=1 ;;
      ENTER) break ;;
      CTRLC|q) tui_restore; trap - INT TERM; return 130 ;;
      EOF) break ;;
      *) ;;
    esac
  done

  tui_restore
  trap - INT TERM
  _tui_nth "$_items" "$_cursor"
}
