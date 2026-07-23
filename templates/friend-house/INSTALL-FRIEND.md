# Friend house pack — Oracle Board + oracle menu

> Pack v0.2 templates for friends who already have **maw**.  
> Goal: board opens, `/go` works, and the terminal shows **ORACLE COUNCIL** (not a bare shell).

These files live in `templates/friend-house/` of `MEYD-605/maw-workboard`.

| File | Purpose |
|------|---------|
| `sshx-shell.sh` | Board shell loop → calls `~/oracle-menu.sh` forever |
| `oracle-menu.sh.template` | Simplified house menu (edit placeholders) |
| `workboard-serve.env.example` | Env vars for serve / password / shell / public origin |
| `INSTALL-FRIEND.md` | This guide |

---

## Prerequisites

- `maw` installed and on `PATH` (`maw --version`)
- Bun (for the workboard plugin)
- Prebuilt board bundle for your OS, **or** a maw-ssh source checkout
- `tmux` recommended (agent attach)

---

## 1) Install maw workboard plugin

```sh
# GitHub owner/repo form (NOT github: prefix)
maw plugin install MEYD-605/maw-workboard

# Local checkout instead:
# maw plugin install ./path/to/maw-workboard
```

Verify:

```sh
maw board --help
# or: maw workboard --help
```

---

## 2) Install board runtime (prebuilt preferred)

Download a prebuilt from the maw-ssh workboard release, then:

```sh
maw board install --prebuilt ./workboard-prebuilt-<os>.tar.gz
maw board status
# expect: installed runtime listed
```

Source build (devs with Rust + npm):

```sh
maw board install --source ~/Code/github.com/MEYD-605/maw-ssh
```

---

## 3) Copy friend-house templates

From this repo (or a tarball of `templates/friend-house/`):

```sh
PACK=./templates/friend-house   # path inside maw-workboard checkout

cp "$PACK/sshx-shell.sh" ~/.sshx-shell.sh
chmod +x ~/.sshx-shell.sh

cp "$PACK/oracle-menu.sh.template" ~/oracle-menu.sh
chmod +x ~/oracle-menu.sh
```

Edit `~/oracle-menu.sh` placeholders:

```sh
HOUSE_NAME="my-house"                 # shown in header
NODE_IP="100.x.y.z"                   # or leave auto (tailscale / local)
AGENT_HINTS="claude:claude-main grok:my-grok hermes:my-hermes"
# format: label:tmux-session  (space-separated)
```

Optional: keep a copy of the env example:

```sh
cp "$PACK/workboard-serve.env.example" ~/.config/maw/workboard-serve.env
# edit secrets there; never commit the real file
```

---

## 4) Export shell + password, then serve

```sh
# Password gate (recommended for any shared / public board)
mkdir -p "$HOME"
umask 077
# printf '%s\n' 'your-board-password' > ~/.sshx-board-password
# chmod 600 ~/.sshx-board-password

export SSHX_BOARD_SHELL="$HOME/.sshx-shell.sh"
export SSHX_BOARD_PASSWORD="$(cat ~/.sshx-board-password 2>/dev/null || true)"
# If empty password file, set explicitly:
# export SSHX_BOARD_PASSWORD='…'

# Public origin only when tunneling (must match the URL friends open):
# export SSHX_BOARD_PUBLIC_ORIGIN='https://your-public-host.example'

maw board serve --no-open --password "${SSHX_BOARD_PASSWORD:-}"
# or: maw board open
```

**Shell binding note:** the board client must run with  
`--shell "$SSHX_BOARD_SHELL"`. If your plugin version does not pass this yet, start the quiet client yourself after server is up, or use a small `workboard-serve.sh` supervisor that does. Confirm with:

```sh
# process list should show --shell …/.sshx-shell.sh
ps aux | grep -E '[s]shx' | head
```

**Do not** redirect the board shell stdout to a log file. That blanks the web terminal.

---

## 5) Verify

```sh
# Health
curl -sS -o /dev/null -w '%{http_code}\n' http://127.0.0.1:3457/api/healthz
# expect: 200

maw board status
maw board password status   # does not print the secret

# Browser
# open http://127.0.0.1:3457/go
# terminal should show: Ψ ORACLE COUNCIL  ·  HOUSE: <your name>
# not: bare user@host %
```

Numbered seats: type `1` / `2` / … to attach the matching tmux session.

---

## Checklist (friend “ครบ”)

**Board**

- [ ] `maw board status` shows installed runtime
- [ ] `healthz` on `:3457` → 200
- [ ] `/go` loads (local or public)
- [ ] password gate works when set
- [ ] client uses `--shell` → `~/.sshx-shell.sh`

**Menu**

- [ ] Board terminal opens **ORACLE COUNCIL** immediately
- [ ] Not a bare zsh/bash prompt
- [ ] Number keys attach live tmux agents
- [ ] Load / memory / disk look sane for the OS

---

## Optional public access

| Path | Notes |
|------|--------|
| trycloudflare | Fast; URL changes on restart |
| Named Cloudflare tunnel | Stable domain |
| Tailscale Serve / Funnel | Funnel needs tailnet admin |

When public: set `SSHX_BOARD_PUBLIC_ORIGIN` (or serve `--override-origin`) to the **same** origin the browser opens. Mismatch → blank page.

See also `workboard-serve.env.example`.

---

## Do not

- Redirect board-shell stdout/stderr to a log (`exec >>/tmp/…` blanks the board)
- Expect the menu without `--shell` / `SSHX_BOARD_SHELL`
- Paste fleet LXC menus wholesale — keep `AGENT_HINTS` local
- Commit real passwords or live session URLs

---

## Layout after install

```text
~/.sshx-shell.sh          # from sshx-shell.sh
~/oracle-menu.sh          # from oracle-menu.sh.template (edited)
~/.sshx-board-password    # optional, mode 600
~/.local/share/maw/workboard/   # runtime (install)
~/.local/state/maw/workboard/   # pids / logs (server only — not shell tty)
```

*friend-house pack v0.2 · MEYD-605/maw-workboard*
