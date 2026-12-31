# CLAUDE.md — dotfiles-FreeBSD

Project memory for Claude Code, auto-loaded every session. The rules every dotgibson repo
shares are vendored from Core and pulled in here:

@core/CLAUDE.fleet.md

This file says only what is true of this repo.

## What this repo is

The **OS-native layer for FreeBSD**, community tier. The i3 desktop is opt-in (`--desktop`). Packages come from `pkg`.

## The rules that bite

- **Never update the base system.** On FreeBSD 15 the base can be packages, from the enabled
  repository `FreeBSD-base`, so a bare `pkg upgrade` replaces the kernel. Everything goes
  through `scripts/freebsd-pkg.sh`, which names the other repositories.
- **Package names lie.** `fd` is a file manager (`fd-find` is the tool), `op` is a sudo-like
  tool (`1password-client2` is 1Password's), shellcheck is `hs-ShellCheck`.
- **Python and Lua packages are listed by origin** (`textproc/py-jc`), because their names
  carry the interpreter's version and change with it.
- **There is no bash, git or sudo on a new machine**, and base tools are BSD ones: no GNU
  `sed -i`, `stat -c`, `date -d`, `readlink -f` assumptions, no `/proc`, no `ip`.
- Linux runners test only the links. `test/full-install.sh` in `freebsd.yml` is the real test.

## Where things are

- `bootstrap.sh`, `install/packages.txt`, `os/`, `zsh/`: as in every OS repo
- `scripts/freebsd-pkg.sh`: pending, upgrade, cleanup and the base reminder
- `test/`: `check-links.sh`, `check-packages.sh`, and `full-install*.sh` (throwaway VMs only)
- `core/`: vendored Core (read-only here)
