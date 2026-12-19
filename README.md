# nix-config

One development environment that I can pull and use anywhere: my Mac at home,
the Ubuntu machine at work and a NixOS VM on the Mac. Inspired by
[mitchellh/nixos-config](https://github.com/mitchellh/nixos-config).

Every machine imports the same user environment in `users/abhishek/`: shell
aliases, Git, Neovim, tmux, lazygit, CLI tools and language servers, all pinned
by `flake.lock`. Machines differ only in a small file under `machines/`.

| Machine | Kind | Login | Shell |
|---|---|---|---|
| `macbook` | nix-darwin + Home Manager | `abhishek` | zsh, owned by Home Manager |
| `ubuntu-work` | standalone Home Manager | `creavoice` | bash, host owns `~/.bashrc` |
| `vm-utm` | NixOS + Home Manager, in UTM on the Mac | `abhishek` | zsh, owned by Home Manager |

## Layout

```
flake.nix               machines and dev shells
lib/mksystem.nix        builds a machine: darwin | Home Manager only | NixOS
machines/<name>.nix     per-machine differences (hardware/ for VM disks and boot)
users/abhishek/
  home.nix              shared environment, `my.*` options
  packages.nix          CLI tools and language servers
  shell.nix             aliases (once, for zsh and bash), direnv, zoxide, fzf
  git.nix               Git settings; identities stay in untracked files
  dotfiles.nix          links ~/.config/{nvim,tmux,lazygit} into this checkout
  darwin.nix            macOS system settings, Homebrew casks
  claude.nix            Claude Code, linked CLAUDE.md and settings.json
  nixos.nix             NixOS login, SSH, Docker, Nix settings
  ssh.pub               public key allowed to SSH into NixOS machines
  dotfiles/             nvim, tmux, lazygit configs (history from abhishekkarki/dotfiles)
shells/                 project shells for ./dev
update.sh  verify.sh    apply and check (make switch / make verify)
bootstrap.sh            first run on non-NixOS Linux
vm/install.sh           partitions and installs the VM (make vm/install)
```

The checkout must live at `~/code/personal/nix-config`. Editor configs are
symlinked into it, so edits under `users/abhishek/dotfiles/` apply immediately
without a rebuild, and lazy.nvim can update `lazy-lock.json`.

## New Mac

1. Install Nix with the [Determinate installer](https://determinate.systems/nix-installer/).
   `users/abhishek/darwin.nix` sets `nix.enable = false` because that installer
   manages the Nix daemon.
2. Clone and apply:

   ```bash
   mkdir -p ~/code/personal
   git clone git@github.com:abhishekkarki/nix-config.git ~/code/personal/nix-config
   cd ~/code/personal/nix-config
   make switch
   ```

   Existing files that Home Manager takes over (such as `~/.zshrc`) are moved
   to `*.before-nix`. If nix-darwin stops on files in `/etc`, it names them;
   rename them to `*.before-nix-darwin` and run `make switch` again.
3. Open a new terminal and run `make verify`.

## New Linux host (Ubuntu)

Install Git and [multi-user Nix](https://nixos.org/download/), reconnect, then:

```bash
mkdir -p ~/code/personal
git clone git@github.com:abhishekkarki/nix-config.git ~/code/personal/nix-config
cd ~/code/personal/nix-config
./bootstrap.sh
```

Bootstrap enables flakes for your user, applies the configuration and adds a
hook to `~/.bashrc` and `~/.profile` (with backups) that sources the generated
`~/.config/nix-config/session.bash`. Nothing else in those files changes.
A login other than `creavoice` needs its own `machines/<name>.nix` and
`homeConfigurations` entry; run with `NIXNAME=<name>`.

## NixOS VM

The VM is driven from the Mac over SSH, like
[mitchellh/nixos-config](https://github.com/mitchellh/nixos-config).

1. Download the **minimal ISO, 64-bit ARM** from
   [nixos.org/download](https://nixos.org/download/#nixos-iso).
2. In UTM: Create a New Virtual Machine, Virtualize, Linux, tick **Use Apple
   Virtualization**, select the ISO. 4 or more CPU cores, 8 GB or more memory,
   64 GB or more disk, no shared directory. Network stays **Shared**.
3. Boot it. At the prompt run `sudo passwd root` (a throwaway password, used
   once), `sudo systemctl start sshd`, and `ip -4 addr` to read the address,
   usually `192.168.64.x`.
4. On the Mac, from this checkout:

   ```bash
   make vm/install NIXADDR=192.168.64.x   # ERASES the VM disk, installs, reboots
   ```

5. Stop the VM, remove the ISO in UTM (Edit > the CD/DVD drive > Clear), start
   it again. Add the VM to `~/.ssh/config` so the other targets find it. The
   VM announces itself over mDNS, so the name keeps working when UTM changes
   its address:

   ```
   Host vm
       HostName vm-utm.local
       User abhishek
       ForwardAgent yes
       IdentityFile ~/.ssh/id_ed25519
       AddKeysToAgent yes
       UseKeychain yes
   ```

6. Then:

   ```bash
   make vm/setup                            # copies the repo in, applies it
   ssh vm ./code/personal/nix-config/verify.sh
   ```

Afterwards, change things on the Mac and run `make vm/switch`, or work inside
the VM (`ssh vm`) with `make switch` like on any other machine. `vm/copy`
overwrites the VM's checkout, `.git` included, so push commits made inside the
VM before using it from the Mac again. Login is by SSH key only
(`users/abhishek/ssh.pub`) and `sudo` needs no password. The installer console
uses a US keyboard layout, so give root a password without symbols, `y` or `z`.
`ForwardAgent` lets Git in the VM use the Mac's SSH agent for GitHub, so keep
the key GitHub knows loaded there (`ssh-add -l`). Set the Git identity in the
VM as on any machine. If the VM is rebuilt, remove the old host key with
`ssh-keygen -R vm-utm.local`.
If UTM reports "The storage device attachment is invalid", move the ISO out of
Downloads, run `xattr -d com.apple.quarantine` on it and select it again.

## Claude Code

Claude Code is installed on every machine from `nixos-unstable`, because it
releases almost daily; everything else stays on the release. It never updates
itself: `make update`, then `make switch`, moves it forward with the rest.

| File | Purpose |
|---|---|
| `users/abhishek/dotfiles/claude/CLAUDE.md` | how I work, read in every session (linked to `~/.claude/CLAUDE.md`) |
| `users/abhishek/dotfiles/claude/settings.json` | shared settings and denied paths (linked to `~/.claude/settings.json`) |
| `AGENTS.md` | rules for agents working on this repo (`CLAUDE.md` imports it) |

Both files are live links, so changes made with `/permissions` or `/config` show
up in `git diff`; review and commit them. Log in once per machine with `claude`
and `/login`; credentials never enter the repo.

In the VM, `claude-free` runs Claude Code without permission prompts. Use it
only there. It can still push with the Mac's GitHub key while you are
connected with `ssh vm`; connect with `ssh -a vm` to withhold the key.

When an agent makes a mistake that a rule would have prevented, add the rule
to that project's `AGENTS.md`, so it doesn't happen again.

## Git identity

Email addresses are not committed. Set them once per machine:

```bash
git config --file ~/.config/git/identity user.email <personal email>
git config --file ~/.config/git/identity-work user.email <work email>   # used under ~/code/work/
```

An existing `~/.gitconfig` still applies and takes precedence.

## Daily use

| Command | Does |
|---|---|
| `make switch` | apply this checkout to the current machine |
| `make verify` | check the result from a fresh login shell |
| `make check` | evaluate every machine and shell for every platform |
| `make update` | move `flake.lock` forward; review, `make switch`, commit |
| `dev [go\|python\|kubernetes\|infra\|ai]` | enter a project shell from any directory |
| `dev check [NAME\|all]` | check one or all project shells |

After pulling changes on another machine: `git pull --ff-only && make switch`.

Aliases: `v` nvim, `lg` lazygit, `ll`/`lt` eza, `k` kubectl, `z` zoxide,
`nixconfig`, `dots`, `personal`, `work`, and `hmgen` on Home Manager-only hosts.

For a project with its own flake, add `use flake` to its `.envrc` and run
`direnv allow`; nix-direnv caches the shell.

## Project shells

| Command | Tools in addition to Git and jq |
|---|---|
| `dev` | Go, Python 3.12, uv, kind, Helm |
| `dev go` | Go, gopls, Delve |
| `dev python` | Python 3.12, uv, Ruff |
| `dev kubernetes` | kind, Helm, yq |
| `dev infra` | Ansible (Terraform comes from the host) |
| `dev ai` | Python and Kubernetes tools, curl |

Docker, kubectl and cluster credentials stay on the host. Edit
`shells/profiles.nix` to change a shell and register new names in `dev`.

## Where to change things

| Change | File |
|---|---|
| Tool on every machine | `users/abhishek/packages.nix` |
| Alias | `users/abhishek/shell.nix` |
| Neovim, tmux, lazygit settings | `users/abhishek/dotfiles/` (no rebuild) |
| One machine only | `machines/<name>.nix` |
| GUI app on the Mac | `homebrew.casks` in `users/abhishek/darwin.nix` |

Stage new files with `git add` before Nix evaluates them. Keep tokens, keys and
work configuration out of this repository.

## Troubleshooting

| Symptom | Action |
|---|---|
| Homebrew copy of a tool wins on the Mac | Open a new terminal; `.zshrc` puts the Nix profile first. Check `type -a nvim`. |
| `devcheck` missing on Ubuntu | Open a new login; check `~/.bashrc` and `~/.profile` for `nix-config/session.bash`. |
| Home Manager reports a file conflict | Inspect the file, back it up, move it aside, rerun. |
| A new session breaks after an update | Keep a shell open. Ubuntu: `home-manager generations`, run an older generation's `activate`. Mac: `sudo darwin-rebuild --rollback`. VM: `sudo nixos-rebuild switch --rollback`, or pick an older entry at boot. |
| Nix warns the Git tree is dirty | Only a warning; uncommitted files are still used if staged. |
