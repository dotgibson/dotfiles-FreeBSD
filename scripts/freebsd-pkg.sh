#!/usr/bin/env bash
# scripts/freebsd-pkg.sh → ~/.local/bin/freebsd-pkg
# The pkg steps os/freebsd.capabilities cannot say in one plain command.
#
#   freebsd-pkg pending             packages an upgrade would change, one name per line
#   freebsd-pkg upgrade [args]      upgrade packages, never the base system
#   freebsd-pkg cleanup [-y]        remove what nothing needs any more, then `base`
#   freebsd-pkg base                how the base system stands and how to update it
#
# WHY NOT PLAIN `pkg upgrade`. On FreeBSD 15 the base system itself can be a set of
# packages, from a repository called FreeBSD-base that is switched on. There, `pkg upgrade`
# also replaces the kernel and the base system, which can need a reboot. `up` promises
# packages only, so every step here names the other repositories.
set -uo pipefail
BASE_REPO=FreeBSD-base

command -v pkg >/dev/null 2>&1 || {
  echo "freebsd-pkg: no pkg here" >&2
  exit 1
}

# Sets REPO_ARGS to "-r <name>" for every enabled repository but the base system's.
repo_args() {
  local name
  REPO_ARGS=()
  while IFS= read -r name; do
    [[ "$name" == "$BASE_REPO" ]] || REPO_ARGS+=(-r "$name")
  done < <(pkg -vv | awk '
    /^Repositories:/ { on = 1; next }
    on && /: \{/     { name = $1; sub(/:$/, "", name) }
    on && /enabled/ && /yes/ { print name }')
  ((${#REPO_ARGS[@]})) || {
    echo "freebsd-pkg: no package repository is enabled (see: pkg -vv)" >&2
    return 1
  }
}

base_is_packaged() { pkg which -q /usr/bin/uname >/dev/null 2>&1; }

# pkg refreshes its catalogue only as root. So this keeps a private copy of pkg's database
# in the cache directory and refreshes THAT, the way Arch's `checkupdates` does. Exits
# non-zero only when it could not answer.
pending() {
  local src db
  # pkg refuses a database that root does not own unless this says it is meant.
  export INSTALL_AS_USER=1
  src="$(pkg config PKG_DBDIR)" && [[ -r "$src/local.sqlite" ]] || return 1
  db="${XDG_CACHE_HOME:-$HOME/.cache}/dotfiles-core/freebsd-pkg"
  mkdir -p "$db" || return 1
  # Start from the system's catalogue, so the first run is not a full download.
  [[ -d "$db/repos" ]] || cp -R "$src/repos" "$db/" 2>/dev/null
  cp -f "$src/local.sqlite" "$db/local.sqlite" || return 1
  pkg -o PKG_DBDIR="$db" update -q >/dev/null || return 1
  # -U: just refreshed. -R: against the repositories. `<`: the installed one is older.
  # Then the name alone (a pkg version never holds a dash), without the base system's.
  pkg -o PKG_DBDIR="$db" version -U -R -q -l '<' | sed -e 's/-[^-]*$//' -e '/^FreeBSD-/d'
}

base() {
  local running kernel userland
  running="$(uname -r)"
  kernel="$(freebsd-version -k 2>/dev/null || echo "$running")"
  userland="$(freebsd-version -u 2>/dev/null || echo unknown)"
  echo "FreeBSD base system: $userland (kernel running: $running)"
  [[ "$kernel" == "$running" ]] ||
    echo "  kernel $kernel is installed but not running: reboot to use it"
  echo "  'up' does not update it. When you are ready:"
  if base_is_packaged; then
    echo "    sudo pkg upgrade -r $BASE_REPO"
  else
    echo "    sudo freebsd-update fetch install"
  fi
}

cmd="${1:-}"
(($#)) && shift
case "$cmd" in
pending) pending ;;
upgrade)
  repo_args || exit 1
  sudo pkg upgrade "${REPO_ARGS[@]}" "$@"
  ;;
cleanup)
  rc=0
  sudo pkg autoremove "$@" || rc=$?
  echo
  base
  exit "$rc"
  ;;
base) base ;;
*)
  echo "usage: freebsd-pkg pending | upgrade [args] | cleanup [-y] | base" >&2
  exit 2
  ;;
esac
