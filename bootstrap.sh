#!/usr/bin/env bash
# dotfiles-FreeBSD/bootstrap.sh
# ──────────────────────────────────────────────────────────────────────────────
# Provision a FreeBSD box from binary packages and wire up the dotfiles. Idempotent, safe
# to re-run. This is the OS-NATIVE layer; Core (zsh/tmux/nvim/git) is vendored under core/.
#
# SHAPE: this file DECLARES what it is and DEFINES the hooks that are FreeBSD's, then hands
# over to Core's bootstrap driver, blib_main (core/lib/bootstrap-lib.sh): the flag loop, the
# escalator, the sudo keepalive, the Core symlinks, the os/ overlays, the ~/.zshrc loader,
# the login shell and the closing report all run from that one definition.
#
# BEFORE THE FIRST RUN: a FreeBSD base system has no bash, no git and no sudo, and this
# script needs all three. README.md ("Getting Started") has the root commands.
# ──────────────────────────────────────────────────────────────────────────────
# `-E` so the ERR trap below fires inside functions too.
set -eEuo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}"

# ── what this bootstrap IS (read by blib_main) ────────────────────────────────
# shellcheck disable=SC2034  # read by the vendored driver, which shellcheck cannot see
BOOTSTRAP_NAME="FreeBSD"
# shellcheck disable=SC2034
BOOTSTRAP_OS=freebsd
# A package that did not install is exit 1: a skipped name is a rename or a drop.
# shellcheck disable=SC2034
BOOTSTRAP_STRICT_DEFAULT=1
# shellcheck disable=SC2034
BLIB_STRICT_WHY="a package that did not install is exit 1 here, always"

# shellcheck disable=SC2329  # the hooks below are called by the vendored driver
bootstrap_usage() {
  cat <<'USAGE'
bootstrap.sh — provision a FreeBSD box and wire up dotfiles.

  ./bootstrap.sh                 full: packages + symlinks + zsh as the login shell
  ./bootstrap.sh --links-only    just (re)create symlinks (no pkg)
  ./bootstrap.sh --dry-run       preview EVERYTHING, change nothing

Needs bash, git and sudo first; as root: pkg install -y bash git sudo

Exit codes: 0 wired and every install completed · 1 wired, but something did not
  install (listed above the exit line) · 2 usage.
USAGE
}

# ── vendored core/ present? (inline: can't source a lib out of core/ before this) ─
for _req in core/zsh/loader.zsh core/lib/ux.sh core/lib/bootstrap-lib.sh; do
  [[ -e "$DOTFILES/$_req" ]] || {
    echo "vendored core/ missing or incomplete (need $_req) — run make sync in dotfiles-core" >&2
    exit 1
  }
done
unset _req
# shellcheck source=core/lib/ux.sh
source "$DOTFILES/core/lib/ux.sh"
# shellcheck source=core/lib/bootstrap-lib.sh
source "$DOTFILES/core/lib/bootstrap-lib.sh"

# Fail loud and located. The BASH_SUBSHELL guard matters: `-E` carries the trap into
# substitutions, where a `read` returning 1 at EOF is normal. A `return N` is the driver
# handing its verdict up, and it has already said why.
_bootstrap_err() {
  local rc="$1" line="$2" cmd="$3"
  ((BASH_SUBSHELL > 0)) && return 0
  [[ "$cmd" == return* ]] && return 0
  blib_warn "bootstrap FAILED (exit $rc) at ${BASH_SOURCE[0]}:${line}: ${cmd}"
  exit "$rc"
}
trap '_bootstrap_err "$?" "$LINENO" "$BASH_COMMAND"' ERR

# ── guard ─────────────────────────────────────────────────────────────────────
# Only a run that would INSTALL needs FreeBSD. Links and previews are allowed anywhere, so
# `make test` proves the wiring on the Linux runner too.
# shellcheck disable=SC2329
bootstrap_guard() {
  [[ "$(uname -s)" == FreeBSD ]] && return 0
  if ((BLIB_LINKS_ONLY)) || _blib_dry; then
    blib_warn "this is not FreeBSD — going on, because this run installs nothing"
    return 0
  fi
  echo "This bootstrap targets FreeBSD; uname says $(uname -s)." >&2
  exit 1
}

# ── the package list ──────────────────────────────────────────────────────────
# blib_read_pkgs_into, not mapfile over a process substitution: that would lose the read's
# exit status and turn a missing list into an empty one.
PKGS=()
_freebsd_packages() {
  blib_read_pkgs_into PKGS "$DOTFILES/install/packages.txt" || exit 1
  ((${#PKGS[@]})) || {
    blib_warn "no packages parsed from $DOTFILES/install/packages.txt — refusing to continue"
    exit 1
  }
}

# shellcheck disable=SC2329
bootstrap_check() {
  _blib_dry || return 0
  _freebsd_packages
  blib_say "would run: pkg update, then install ${#PKGS[@]} packages from install/packages.txt"
  blib_say "would install: ${PKGS[*]}"
}

# shellcheck disable=SC2329
bootstrap_provision() {
  _freebsd_packages
  # No full upgrade here: pkg pulls in the newer libraries a package needs by itself, and
  # upgrading everything else is `up`'s job. The base system is never touched.
  blib_say "pkg catalogue"
  blib_priv pkg update

  blib_say "packages (${#PKGS[@]} from install/packages.txt)"
  _freebsd_install "${PKGS[@]}"
}

# _freebsd_install <name>… — pkg aborts the whole transaction on one unknown name, so retry
# one by one on failure and record what is missing.
# shellcheck disable=SC2329
_freebsd_install() {
  if blib_priv pkg install -y "$@"; then
    blib_ok "packages installed ($# requested)"
    return 0
  fi
  blib_say "bulk install hit a snag — retrying package by package"
  local p
  for p in "$@"; do
    blib_priv pkg install -y "$p" ||
      blib_note_fail "package '$p' — did not install; it may be renamed, dropped, or missing from this quarter's build: pkg search $p"
  done
}

# ── the desktop (opt-in: ./bootstrap.sh --desktop) ────────────────────────────
# Declaring this is what turns Core's --desktop on: the packages here, then Core installs the
# fonts, enables xrdp and links the configs. Only on a Core whose desktop knows FreeBSD's
# rc.conf; on an older one the flag stays unknown instead of leaving half a desktop.
if grep -q sysrc "$DOTFILES/core/lib/desktop-lib.sh" 2>/dev/null; then
  # shellcheck disable=SC2329
  bootstrap_desktop() {
    local -a pkgs=()
    blib_read_pkgs_into pkgs "$DOTFILES/install/desktop-packages.txt" || {
      blib_note_fail "desktop: install/desktop-packages.txt is not readable — no desktop packages installed"
      return 0
    }
    blib_say "desktop packages (${#pkgs[@]} from install/desktop-packages.txt)"
    _freebsd_install "${pkgs[@]}"
  }
fi

# ── this repo's own links ─────────────────────────────────────────────────────
# shellcheck disable=SC2329
bootstrap_wire_post_loader() {
  blib_link "$DOTFILES/zsh/zshenv.zsh" "$HOME/.zshenv"
  blib_link "$DOTFILES/zsh/zprofile.zsh" "$CONFIG/zsh/.zprofile"
  # What os/freebsd.capabilities runs by name.
  blib_link "$DOTFILES/scripts/freebsd-pkg.sh" "$HOME/.local/bin/freebsd-pkg"
}

# shellcheck disable=SC2329
bootstrap_closing() { # <degraded 0|1>
  # shellcheck disable=SC2034  # read by the driver's closing line
  BLIB_NEXT_HINT="open a new shell or: exec zsh — then verify with:  core-doctor"
  return 0
}

blib_main "$@"
