#!/usr/bin/env bash
# Friend-house board shell — Oracle Board terminal backend.
#
# sshx client should start this as the session shell:
#   export SSHX_BOARD_SHELL="$HOME/.sshx-shell.sh"
#   # plugin / serve path must pass --shell "$SSHX_BOARD_SHELL" to sshx client
#
# CRITICAL: do NOT redirect stdout/stderr of this script (or the menu) to a log
# file. Redirecting the board shell blanks the web terminal (known bug).
# Logs belong in a separate supervisor process, never here.

set -u

export TERM="${TERM:-xterm-256color}"
export PATH="${HOME}/.local/bin:/usr/local/bin:/opt/homebrew/bin:/usr/bin:/bin:/usr/sbin:/sbin:${PATH:-}"

cd "${HOME}" 2>/dev/null || true

MENU="${ORACLE_MENU:-${HOME}/oracle-menu.sh}"
if [[ ! -x "$MENU" && -f "$MENU" ]]; then
  chmod +x "$MENU" 2>/dev/null || true
fi

# Loop forever so quitting the menu keeps the board session alive.
# NEVER: exec >>/tmp/board.log  (eats stdout → black board)
while true; do
  if [[ -x "$MENU" ]]; then
    # Intentionally leave stdout/stderr on the tty (sshx PTY).
    "$MENU" || true
  else
    printf '\n[sshx-shell] missing executable menu: %s\n' "$MENU"
    printf '[sshx-shell] install templates/friend-house/oracle-menu.sh.template → ~/oracle-menu.sh\n'
    printf '[sshx-shell] dropping to interactive bash (type exit to retry menu)\n\n'
  fi
  printf '\n[menu exited — relaunch in 1s · Ctrl-C only if you mean it]\n'
  sleep 1
  # Fallback interactive shell if menu is missing/broken (keeps session URL stable).
  if [[ ! -x "$MENU" ]]; then
    bash -i || true
  fi
done
