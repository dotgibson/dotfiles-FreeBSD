#!/usr/bin/env bash
# test/check-packages.sh — is install/packages.txt well-formed, and does every name in it
# still exist in the FreeBSD package repository? Installs nothing.
#
# The duplicate check runs anywhere. Resolution needs pkg, so it runs on FreeBSD only: the
# freebsd workflow runs it in a virtual machine.
#
# Exit codes: 0 fine (or no pkg here) · 1 could not check · 2 a name failed.
set -uo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." || exit 1
# shellcheck source=core/lib/ux.sh
source core/lib/ux.sh || exit 1
# shellcheck source=core/lib/bootstrap-lib.sh
source core/lib/bootstrap-lib.sh || exit 1

manifest="${1:-install/packages.txt}"
# The same parser bootstrap.sh uses, so this checks the names that would be installed.
pkgs=()
blib_read_pkgs_into pkgs "$manifest" || exit 1
((${#pkgs[@]})) || {
  echo "$manifest parsed to zero package names" >&2
  exit 1
}
echo "$manifest: ${#pkgs[@]} names"

rc=0
dupes="$(printf '%s\n' "${pkgs[@]}" | sort | uniq -d)"
if [[ -n "$dupes" ]]; then
  printf 'listed twice:\n%s\n' "$dupes" >&2
  rc=2
fi

# Ask the OS, not `command -v pkg`: other systems ship an unrelated `pkg`.
if [[ "$(uname -s)" != FreeBSD ]]; then
  echo "not FreeBSD: names not looked up (the freebsd workflow does that)"
  exit "$rc"
fi

# An empty catalogue would call every name missing. That is not an answer.
if [[ -z "$(pkg rquery '%n' pkg 2>/dev/null)" ]]; then
  echo "pkg has no catalogue yet: run 'sudo pkg update' first" >&2
  exit 1
fi
missing=()
for p in "${pkgs[@]}"; do
  [[ -n "$(pkg rquery '%n' "$p" 2>/dev/null)" ]] || missing+=("$p")
done
if ((${#missing[@]})); then
  printf 'not in the package repository (renamed, dropped, or failed to build this time):\n' >&2
  printf '    %s\n' "${missing[@]}" >&2
  echo "Look for a new name with 'pkg search', or see https://www.freshports.org" >&2
  exit 2
fi
echo "all names resolve"
exit "$rc"
