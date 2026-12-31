#!/usr/bin/env bash
# test/full-install-user.sh — the part of full-install.sh that runs as an ordinary user.
set -uo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." || exit 1
rc=0
ok() { printf '  ok   %s\n' "$*"; }
bad() {
  printf '  FAIL %s\n' "$*" >&2
  rc=1
}
check() { # check <what> <command...>
  local what="$1" out
  shift
  if out="$("$@" 2>&1)"; then ok "$what"; else bad "$what: $(tail -n 15 <<<"$out")"; fi
}
section() { printf '\n== %s\n' "$*"; }
export DOTFILES_NO_AUTOTMUX=1 TERM=xterm-256color

section "package names"
sudo pkg update -q
test/check-packages.sh || bad "check-packages"

section "bootstrap"
./bootstrap.sh || bad "bootstrap exited $?"
section "bootstrap again changes nothing"
if ./bootstrap.sh >/tmp/second.log 2>&1; then ok "second run"; else bad "second run: $(tail -n 30 /tmp/second.log)"; fi
export PATH="$HOME/.local/bin:$PATH"

section "every tool is on PATH"
for t in zsh tmux eza bat fd rg zoxide fzf delta btop tldr dust procs sd duf gron jc glow gum xh \
  doggo yq jnv jj difft ast-grep ouch lnav gping hyperfine viddy carapace git-absorb shellcheck \
  shfmt starship atuin yazi lazygit gh uv op nvim tree-sitter node npm python3 pip go ruby cargo \
  lua54 lua-language-server stylua luacheck gopls golangci-lint rust-analyzer terraform-ls buf \
  ruff ty yamllint curl wget jq w3m direnv gawk; do
  command -v "$t" >/dev/null || bad "missing: $t"
done

section "the shell"
zsh -lic 'core-doctor' </dev/null 2>&1 | tail -n 60
complaint="$(zsh -lic true </dev/null 2>&1 >/dev/null)"
if [[ -z "$complaint" ]]; then ok "zsh starts without a complaint"; else bad "zsh says: $complaint"; fi
addresses="$(zsh -ic localip </dev/null 2>/dev/null)"
if [[ "$addresses" == *.*.* ]]; then ok "localip: $addresses"; else bad "localip printed: $addresses"; fi

section "updates never include the base system"
freebsd-pkg base || bad "freebsd-pkg base"
freebsd-pkg pending >/tmp/pending || bad "freebsd-pkg pending exited $?"
echo "pending: $(wc -l </tmp/pending)"
cat /tmp/pending
if grep -q '^FreeBSD-' /tmp/pending; then bad "pending lists the base system"; else ok "pending"; fi
freebsd-pkg upgrade -n >/tmp/upgrade 2>&1
cat /tmp/upgrade
if grep -q 'FreeBSD-base' /tmp/upgrade; then bad "upgrade touches the base system"; else ok "upgrade"; fi
sudo pkg autoremove -n 2>&1 | tee /tmp/autoremove
if grep -q 'FreeBSD-' /tmp/autoremove; then bad "cleanup would remove the base system"; else ok "cleanup"; fi

section "tmux"
check "tmux starts with the configuration" tmux new-session -d -s t
tmux show-messages | tail -n 5
check "status bar script" bash core/tmux/scripts/tmux-netinfo.sh
bash core/tmux/scripts/tmux-netinfo.sh
echo
tmux kill-server

section "Neovim"
timeout 600 nvim --headless '+Lazy! restore' +qa >/tmp/nvim.log 2>&1 || bad "plugin install: $(tail -n 20 /tmp/nvim.log)"
timeout 120 nvim --headless README.md +qa 2>&1 | tee /tmp/nvim2.log
if grep -qE 'E[0-9]+:|Error' /tmp/nvim2.log; then bad "Neovim starts with errors"; else ok "Neovim starts"; fi

section "daily job"
zsh -ic maint-install </dev/null || bad "maint-install"
if crontab -l | grep -F dotfiles-maint; then ok "scheduled in cron"; else bad "nothing in the crontab"; fi
# Core v7.25.0 fails three steps here, all fixed in later Core commits (the tmux pair in
# dotgibson/dotfiles-core#1374; a half-installed Neovim parser in #1370). They are allowed for
# that one version, so the first sync past it checks everything again.
known='^$'
if grep -qx 'core_version=7.25.0' core.lock; then
  known='✗ tmux: install new plugins\|✗ tmux: update plugins\|✗ neovim: Lazy sync'
  export MAINT_TPM_TIMEOUT=60 # each of the two waits out its whole limit
fi
timeout --foreground 1200 bash core/maint/dotfiles-maint.sh >/tmp/maint.log 2>&1 || bad "maint exited $?"
tail -n 80 /tmp/maint.log
if grep '✗' /tmp/maint.log | grep -v "$known"; then
  bad "the daily job reported a failure"
else
  ok "daily job (steps allowed to fail with this Core: $(grep '✗' /tmp/maint.log | grep -c "$known"))"
fi
find "$HOME/.local/state" -name '*maint*' -type f 2>/dev/null | head

exit "$rc"
