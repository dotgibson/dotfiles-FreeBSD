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
su -l tester -c 'cd ~/dotfiles-FreeBSD && bash test/full-install-user.sh'
[ "$(pw usershow tester | cut -d: -f10)" = /usr/local/bin/zsh ] || {
  echo "FAIL: zsh is not the login shell: $(pw usershow tester)" >&2
  exit 1
}
echo "zsh is the login shell"
df -h /
