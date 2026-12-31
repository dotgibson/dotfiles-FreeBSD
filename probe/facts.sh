#!/bin/sh
export ASSUME_ALWAYS_YES=yes
echo "## os"; freebsd-version -kru; uname -mp; pkg -v; cat /etc/os-release; ls /etc/pkg /usr/local/etc/pkg/repos 2>/dev/null
pkg -vv | sed -n '/Repositories/,$p'
echo "## base pkg?"; pkg which /usr/bin/uname; pkg info | wc -l; pkg info -q | head -40
echo "## base tools"; for t in timeout gtimeout getent chsh pw sha256sum shasum realpath stat clang-format clang cc unzip base64 xargs less curl fetch perl python3 crontab at zsh jot seq tac flock sudo doas mdo script; do printf '%s=%s ' $t "$(command -v $t)"; done; echo
ls /dev/fd | head; mount
echo "## names"; pkg update -q; for p in $(cat probe/names.txt); do r=$(pkg rquery '%n-%v (%o)' "$p" 2>/dev/null | tr '\n' ' '); echo "$p => ${r:-MISSING}"; done
echo "## generic search"; for s in pynvim jc luacheck '^npm' '^node[0-9]*-' '^ruby' '^gem' pip- luarocks llvm2 '^python3' clang; do echo "-- $s"; pkg search -q "$s" | head -12; done
echo "## install size"; pkg install -n $(for p in $(cat probe/names.txt); do pkg rquery '%n' "$p" >/dev/null 2>&1 && [ -n "$(pkg rquery '%n' "$p")" ] && echo $p; done) | tail -15
echo "## count verbs"; pkg version -vRL= | head; echo rc=$?; pkg upgrade -n | head -20; echo; su -m nobody -c 'pkg version -RL=; echo rc=$?; pkg upgrade -n' | tail -5
echo "## freebsd-update"; freebsd-update --help 2>&1 | head -5; grep -v '^#' /etc/freebsd-update.conf | head
sysctl -n kern.boottime kern.hostuuid
