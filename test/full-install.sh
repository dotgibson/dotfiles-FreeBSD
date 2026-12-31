#!/bin/sh
# test/full-install.sh — install everything on a throwaway FreeBSD machine and check it.
# Run as root by .github/workflows/freebsd.yml. It creates a user and changes sudoers, so
# never run it on a machine you keep; it refuses unless CI says it is one.
set -eu
[ "$(uname -s)" = FreeBSD ] || { echo "FreeBSD only" >&2; exit 1; }
[ "${GITHUB_ACTIONS:-${CI:-}}" = true ] || { echo "throwaway machines only (CI is not set)" >&2; exit 1; }
[ "$(id -u)" = 0 ] || { echo "needs root" >&2; exit 1; }

# README.md's commands for a new machine.
pkg install -y bash git sudo
echo '%wheel ALL=(ALL:ALL) NOPASSWD: ALL' >/usr/local/etc/sudoers.d/wheel
pw useradd tester -m -G wheel -s /bin/sh

# A copy the user owns, as a clone would be.
cp -R "$(pwd)" /home/tester/dotfiles-FreeBSD
chown -R tester /home/tester/dotfiles-FreeBSD
df -h /
su -l tester -c 'cd ~/dotfiles-FreeBSD && sudo pkg update -q && ./bootstrap.sh'
[ "$(pw usershow tester | cut -d: -f10)" = /usr/local/bin/zsh ] || {
  echo "FAIL: zsh is not the login shell: $(pw usershow tester)" >&2
  exit 1
}
echo "zsh is the login shell"
df -h /

# The desktop, once the vendored Core has FreeBSD's part of it (bootstrap.sh says when).
if su -l tester -c 'cd ~/dotfiles-FreeBSD && ./bootstrap.sh --help' | grep -q -- '^  --desktop'; then
  su -l tester -c 'cd ~/dotfiles-FreeBSD && test/check-packages.sh install/desktop-packages.txt && ./bootstrap.sh --desktop && ./bootstrap.sh --desktop'
  sh test/desktop.sh "$(pwd)/desktop-pictures"
else
  echo "no desktop yet: this Core does not have FreeBSD's part"
fi
df -h /
