# Changelog

All notable changes to **dotfiles-FreeBSD** are recorded here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

This covers the FreeBSD layer only. The version of Core it carries is in
[`core.lock`](core.lock), and changes to Core are in dotfiles-core's own changelog.

## [Unreleased]

### Added

- **An optional desktop.** `./bootstrap.sh --desktop` installs i3, the three-island bar and a
  translucent terminal under a FreeBSD wallpaper, reached over remote desktop
  (RDP), on FreeBSD 15.2 and 14.5.
- **The FreeBSD layer, terminal only.** `./bootstrap.sh` installs the tools from `pkg`, links
  the shared configuration and makes zsh the login shell, on FreeBSD 15.2 and 14.5.
- **`up` updates packages and never the base system**, including on FreeBSD 15, where the base
  system can be packages too. It ends with how the base system stands; `base-check` shows it.

### Fixed

- **The prompt's ❖ and ✘, and the ✨ in Core's update line, no longer show as empty boxes** on
  the desktop. The terminal font lacks them, so two fallback fonts are installed too. Run
  `./bootstrap.sh --desktop` again to get them.
- **Neovim's Ruby tools install.** FreeBSD packages `gem` apart from `ruby`, so `ruby-lsp` and
  `rubocop` failed with "Could not find executable gem". `gem` is now installed too.
