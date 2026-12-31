<!-- Back to top link -->
<a id="readme-top"></a>

<!-- Project Shields -->
<div align="center"><nobr>

[![dotgibson][dotgibson-shield]][dotgibson-url]<!--
-->[![CI][ci-shield]][ci-url]<!--
-->![Last Commit][lastcommit-shield]<!--
-->[![Contributors][contributors-shield]][contributors-url]<!--
-->[![Forks][forks-shield]][forks-url]<!--
-->[![Stargazers][stars-shield]][stars-url]<!--
-->[![Issues][issues-shield]][issues-url]<!--
-->[![MIT License][license-shield]][license-url]

</nobr></div>

# dotfiles-FreeBSD

The FreeBSD layer of [dotgibson](https://github.com/dotgibson): the same zsh, tmux, Neovim,
prompt and shortcuts as every other machine, installed from FreeBSD's own packages.

> **Community-maintained.** It gets every shared update and is tested on each change, but it is
> not used daily by the author. The desktop is optional: see [Desktop](#desktop).

Tested on FreeBSD 15.2 and 14.5, on Intel and AMD (amd64). ARM is untested.

## Getting Started

FreeBSD starts without `bash`, `git` or `sudo`, and the installer needs all three. As root,
with your own user name in place of `you`:

```sh
pkg install -y bash git sudo
echo '%wheel ALL=(ALL:ALL) ALL' > /usr/local/etc/sudoers.d/wheel
pw groupmod wheel -m you
```

Log out and back in as yourself, then:

```sh
git clone https://github.com/dotgibson/dotfiles-FreeBSD ~/dotfiles-FreeBSD
cd ~/dotfiles-FreeBSD
./bootstrap.sh
```

It installs the packages, links the configuration and makes zsh your login shell. Open a new
terminal, then run `core-doctor` to check it. It is safe to run again. `--dry-run` shows
everything it would do and changes nothing; `--links-only` skips the packages.

## Desktop

```sh
./bootstrap.sh --desktop
sudo passwd "$USER"   # remote desktop needs a password
```

This also installs the fleet's tiling desktop (i3, the three-island bar, a translucent
terminal) and turns on xrdp. Then connect any remote desktop (RDP) client to the machine: the
login opens the desktop, with a FreeBSD wallpaper. For another picture, write its path in
`~/.config/dotfiles/desktop-wallpaper`. The keys and settings are in
[`core/linux-desktop/README.md`](core/linux-desktop/README.md).

Restarting and shutting down from the power menu ask for your password in a terminal. FreeBSD
allows them without one only to root and the `operator` group, and that group can also read
every disk directly, so the installer does not add you to it.

## Updating

`up` updates your **packages** and never the FreeBSD base system, which can need a reboot. It
ends by saying how the base system stands and which command updates it. `base-check` says the
same at any time.

This matters most on FreeBSD 15, where the base system can itself be made of packages. There a
plain `pkg upgrade` would replace it too, so use `up` or `pkgu`.

`maint-install` sets up the daily maintenance job, through cron. It does not upgrade system
packages here.

## What is different on FreeBSD

- `sesh` and `watchexec` have no FreeBSD package, so they are left out.
- Languages (Node, Python, Go, Ruby, Rust, Lua) come from `pkg`, not `mise`.
- Neovim's language servers come from `pkg` where FreeBSD packages them. `clangd`, Zig, Java
  and Terraform are large, so they are listed but switched off in `install/packages.txt`.
- The 1Password command is the package `1password-client2`. The package named `op` is a
  different program.

## What is in this layer

- `bootstrap.sh`: installs the packages and links everything
- `install/packages.txt`: the package list
- `os/freebsd.zsh`: paths, `pkg` shortcuts, tmux on login ([the list](aliases.md))
- `os/freebsd.capabilities`: how Core's `up` and `core-doctor` work here
- `scripts/freebsd-pkg.sh`: the update steps that keep the base system out
- `test/`: `make test` runs anywhere; `test/full-install.sh` runs in FreeBSD virtual machines
- `core/`: the shared layer, vendored from
  [dotfiles-core](https://github.com/dotgibson/dotfiles-core). Never edit it here; it arrives
  as a pull request with each Core release

`make help` lists the local checks.

## License

MIT. See [`LICENSE`](LICENSE).

<!-- Markdown Links & Images -->
[dotgibson-shield]: https://img.shields.io/github/v/release/dotgibson/dotfiles-core?style=plastic&label=dotgibson&labelColor=181717&logo=data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAIAAAD8GO2jAAAF1klEQVR4nLSWbUxT7RnHr9PT09MXSltaoC9QXkqR16Iwhb0Iw8VYYE7jPri5aBaZzpmFZbpolpn4QeMyM%2BM%2B7MVt0Q9LNJIlxCzqxGWS6aKAig51vBQKIi3QltpCS0%2Fbc879pD1N3%2Bnz4fG5Pl2977v%2F331d131f5%2BZrddWQZAgAgy9uCRlefICzT6GeIsP%2FXF15kahmu9JglGmLRQoRQdIQWgu77BuWGe%2Fo%2BOqym8odApaWomTT1%2Bl2HqirahaTuJ9kQMggkgYhDRGfRiQDZBi9fuf52%2BD7l1b3ZhRcmq%2FMnBHmibuO7fvWoTalVoDjQRwL8RGgEOtzB0MbtBDnkRjGR0AgTK%2BQfNukr1LKXlhXKZpJSxTKGoFSq9vf16tQ8%2FiEh094Vu0L449mLGMup20DRWuFYVCiFm%2BvU36nTbOlMB%2BnCDxIOBzhvv6nFpc3TS0dUKDRHzh1Jk9O8wlPYN326Oa%2FJobnN8shAOxqKjrdXa8WSnGKWPewR%2FuHLG5P8oKUFJHi%2FH19F6UKEQ%2BnbJap27%2B%2BtWR15VAHgLkV%2F%2F0xW6OuQCfNE4PgmyX6f0xZKYbJDuj43lmtoYqHU%2FaZdwNXr4eoUG51zqgw%2B%2FCtrbm0UCeRynBhqVj2YC4RNC%2FuqStbKkydAODzeO7%2B6QYTpnOIYgB729R729RY9DAGafb0wDOHLwAA5vKK1mJNFoCpsxeLLn%2Fy91uU359719%2FfVXL%2BSM35IzU9rcXciCcQujz0imOfbGhOB0jkGo2hFQBW7Quzr0Zzq6vyBT%2FuKY%2BHErfBmQWLK1Lhr6l1OkleCqC0poPb%2FuTwv3OrA8DPDhgkokgLmLX77o86kqcGJmaj5xjr1JWlAAr1Js75MDEGAAI%2B1mvWX%2F1JY29XmYDPS5ZoNsrM24si1xSh3%2FRbGBYlz%2F73g41ztqliqYv1onyVHgDocMjjXASAKycavlqnZBHa2ajcasjv%2B8MbAPhRV9nI5MezB41crIPPHWOW9Gtl9XhDDCMCokIqSwGQ4shvyucFhEQCnqlSdm9k%2BdKt6XM%2FqO7aof7t8YbIIW5SHdpVIhUTAOAP0L8bmM3MHgJwByidQCgnhSmAqOEYnQ8AgRBr%2FuUzKsgggIs3pyVCfkeTCgAmFtaNOgm39C%2F3511r2W8JYvIAJbIaAwQ3vKAEoVgRaTQIBYKxqxgMs6euvdUXiQDgeHd5rV7K1fb2kC2rOgaYghQBMJ5grI3HUGuuhQiNIOWq8sy%2FLTgCKplgT0ZtCyprWw7%2FvKCyNr6yQqYg8cim59a9KQDnwv84R1%2F99UwAzsMya4vxeOYLN7YePGG%2BcAPjxXS%2BoavknFfOlRTAh8nHKNqLa1v2ZwK6dxQZtHk5ahu3%2FcYmLsoh%2B%2FsUgN%2BztDQzEvkYFBurGnan%2FS1%2B1P98L1FbxLIPzh193X%2FtwbmjiGUBYHd5nVFRCABPlxdtfh%2B3LHGKxof%2Bqo90C6yj58yi9Tm1kWjr94ZXsGhTuDuynAx2z0245yY4X06Kf9HWFd0N%2BuPbsUR64%2B3a57Erig2qIoOIlJSUNE69GWTZRFufXvRNL%2Fo2ywyJE1fMP6xWqHBEP5yfvP7%2FbAAAsFufG01mkVCqkGvLyrbNTD2mw9kfDckmE0oudx9rUZfhiF5Zd%2F%2F00QDF0NkBTJhanB3e0riHJIRKhXarqWfdu%2Bx0WnOot1ftuNR90lhQzEO0L7B2YvCm3b%2BWNI%2ByffSLq757%2BPcquYaIvBtgdcXycuzO9MzTFdccd9IwDNMVlDaXbzPXtxsVhQRDEQzl8i6d%2Buf12Y%2BONDVMo6vOfHWJxHLz3l811u8WAEZABCNAAHSI8n8k2HABKRJjLJ8JECxFMAE%2BHXhiGb7yn35vcCNDKVsEcSuv%2BEpn%2B7Etla0CwAQIOBLBhrkt85kAnwm8mX95e%2FTOa9vUZiIxQI43r0Kura9uN5SYNMoyuVDGZ2nK73C65iy28Rezo44152bSKYAvz3ifVA1lDn0WAAD%2F%2F%2FWvXexgMwqgAAAAAElFTkSuQmCC
[dotgibson-url]: https://github.com/dotgibson/dotfiles-core/releases/latest
[ci-shield]: https://img.shields.io/github/check-runs/dotgibson/dotfiles-FreeBSD/main?style=plastic&logo=githubactions&logoColor=white&label=CI
[ci-url]: https://github.com/dotgibson/dotfiles-FreeBSD/actions?query=branch%3Amain
[lastcommit-shield]: https://img.shields.io/github/last-commit/dotgibson/dotfiles-FreeBSD?branch=main&style=plastic&logo=git&logoColor=white
[contributors-shield]: https://img.shields.io/github/contributors/dotgibson/dotfiles-FreeBSD.svg?style=plastic&logo=github
[contributors-url]: https://github.com/dotgibson/dotfiles-FreeBSD/graphs/contributors
[forks-shield]: https://img.shields.io/github/forks/dotgibson/dotfiles-FreeBSD.svg?style=plastic&logo=github
[forks-url]: https://github.com/dotgibson/dotfiles-FreeBSD/network/members
[stars-shield]: https://img.shields.io/github/stars/dotgibson/dotfiles-FreeBSD.svg?style=plastic&logo=github
[stars-url]: https://github.com/dotgibson/dotfiles-FreeBSD/stargazers
[issues-shield]: https://img.shields.io/github/issues/dotgibson/dotfiles-FreeBSD?style=plastic&logo=github
[issues-url]: https://github.com/dotgibson/dotfiles-FreeBSD/issues
[license-shield]: https://img.shields.io/github/license/dotgibson/dotfiles-FreeBSD.svg?style=plastic
[license-url]: https://github.com/dotgibson/dotfiles-FreeBSD/blob/main/LICENSE
