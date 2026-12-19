# nix-config

One Nix flake that builds the same user environment on three machines:
`macbook` (nix-darwin + Home Manager), `vm-utm` (NixOS in UTM on the Mac) and
`ubuntu-work` (standalone Home Manager). README.md explains the layout.

## Commands

- `git add -A` before any Nix command: a flake only sees files Git tracks.
- `make check` evaluates every machine and shell for every platform. Run it
  after every change to a .nix file.
- `nix build --no-link .#darwinConfigurations.macbook.system` builds the Mac
  without applying it and needs no password. Use it to test Mac changes.
- `make switch` applies the checkout to this machine. On the Mac it needs
  `sudo`: ask the user to run it.
- `make vm/switch` copies the checkout into the VM and applies it there. No
  password needed.
- `./dev check all` tests every project shell; `make verify` checks the applied
  result from a fresh login shell.

## Where changes go

- Tools on every machine: users/abhishek/packages.nix
- Aliases and shell: users/abhishek/shell.nix
- Claude Code and its files: users/abhishek/claude.nix, users/abhishek/dotfiles/claude/
- nvim, tmux, lazygit: users/abhishek/dotfiles/ (live links, no rebuild)
- Project shells: shells/profiles.nix, plus the name list in ./dev
- Mac system and apps: users/abhishek/darwin.nix; NixOS system: users/abhishek/nixos.nix
- One machine only: machines/<name>.nix

## Rules

- Keep ubuntu-work working: there the host owns ~/.bashrc; only the hook in
  session.bash is ours.
- Leave flake.lock alone unless asked; `make update` moves it.
- Only public keys belong here (users/abhishek/ssh.pub). No emails, tokens,
  passwords or private keys.
- users/abhishek/dotfiles came from abhishekkarki/dotfiles with history; edit it
  in place like any other folder.
