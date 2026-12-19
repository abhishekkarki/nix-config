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
  nixos.nix             NixOS login, SSH, Docker, Nix settings
  ssh.pub               public key allowed to SSH into NixOS machines
  dotfiles/             nvim, tmux, lazygit configs (history from abhishekkarki/dotfiles)
shells/                 project shells for ./dev
update.sh  verify.sh    apply and check (make switch / make verify)
bootstrap.sh            first run on non-NixOS Linux
vm/install.sh           partitions and installs the VM (make vm/bootstrap0)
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
   make vm/bootstrap0 NIXADDR=192.168.64.x   # ERASES the VM disk, installs, reboots
   ```

5. When it has rebooted, remove the ISO in UTM (CD/DVD > Clear), then:

   ```bash
   make vm/bootstrap NIXADDR=192.168.64.x    # copies the repo in, applies it
   make vm/ssh NIXADDR=192.168.64.x
   ./code/personal/nix-config/verify.sh       # inside the VM
   ```

Afterwards, change things on the Mac and run `make vm/switch NIXADDR=...`, or
work inside the VM with `make switch` like on any other machine. `vm/copy`
overwrites the VM's checkout, `.git` included, so commit inside the VM before
using it from the Mac again. Login is by SSH key only (`users/abhishek/ssh.pub`)
and `sudo` needs no password. Add `Host vm` with the address to `~/.ssh/config`
to type `ssh vm`. If the VM is rebuilt, remove the old host key with
`ssh-keygen -R <address>`.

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
