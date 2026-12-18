# nix-config

Use this repository to set up development tools on Linux. Select a shell for each task. Keep your project in its usual directory.

**Scope** · Stages 1 to 3 · [Reference commit 5cefde8](https://github.com/abhishekkarki/nix-config/tree/5cefde8370e53b6a3535427f483e93ec5dfa849d)

[Choose a setup](#choose-a-setup) · [Install on Linux](#install-on-linux) · [Set up the user account](#set-up-the-user-account) · [Daily use](#daily-use) · [Maintenance](#maintenance) · [Troubleshooting](#troubleshooting)

## Choose a setup

| Your environment | Procedure | Result |
|---|---|---|
| An existing Linux machine, x86-64 or ARM64 | [Install on Linux](#install-on-linux) | Six development shells for your current account |
| Ubuntu 24.04 on x86-64, user `creavoice` | Complete the Linux procedure. Then [set up the user account](#set-up-the-user-account). | The shells, personal applications, Bash settings and dotfiles |
| Mac with access to an existing Linux machine | [Use SSH](#use-a-mac) | The tools run on the Linux machine |
| Mac for local Linux work | [Create one Ubuntu VM](#use-a-mac) | Run the Linux shells inside the VM |
| Native macOS | No Darwin configuration in this revision | Use SSH or a Linux VM |

### What the repository controls

A development shell is a Bash session with a selected set of tools. It uses the files and network of the host.
If two projects need different tools, select a different shell for each project.

| Component | Purpose | Limit |
|---|---|---|
| Nix and [flake.lock](flake.lock) | Select the same package sources on each supported machine. | The first use can download packages or build them locally. |
| [Development shells](shells/profiles.nix) | Add tools to the current session. | The shell can also use programs from the host. It provides no security isolation. |
| [Home Manager](hosts/ubuntu-work/home.nix) | Install personal applications and manage configuration links. | Activation changes the user account. The changes remain after you exit the shell. |
| [Dotfiles](https://github.com/abhishekkarki/dotfiles) and [dotfiles.rev](dotfiles.rev) | Select the editable configuration for Neovim, tmux and LazyGit. | Local edits stay on that machine until you commit and push them. |

The operating system, Docker, kubectl and Terraform remain on the host. Keep their versions in your host records.
Keep application dependencies in each project. Examples include `go.sum` and `uv.lock`.
This repository does not install NixOS, restore databases or create clusters. It does not supply credentials.

## Use a Mac

### Use the existing Linux environment

Use this option if the Mac can reach your Linux machine. Open Terminal on the Mac.
Connect to the host through your usual network or VPN. Replace the host name if necessary.

```bash
ssh creavoice@cl-abk-test
```

In the remote shell, run the following commands.

```bash
hostname
dev list
devcheck
```

The files and tools stay on the Linux machine. You do not need Nix on the Mac for this procedure.

### Create a local Ubuntu VM

Use this option for local work. Install [Multipass](https://multipass.run/) on the Mac.
Check the Mac architecture in Terminal. Apple silicon uses ARM64. Intel uses x86-64.

```bash
uname -m
```

The following example allocates two CPUs, 4 GiB of memory and a 30 GiB disk.
Adjust the values for your Mac.

```bash
multipass launch 24.04 --name nix-dev --cpus 2 --memory 4G --disk 30G
multipass shell nix-dev
```

Run `uname -m` inside Ubuntu. Expect `aarch64` on Apple silicon or `x86_64` on Intel.
Follow [Install on Linux](#install-on-linux) in the guest. After the Nix installation, exit the guest shell.
Run `multipass shell nix-dev` again from the Mac.

Use `./dev` with the default Multipass account. The full bootstrap checks the account name and CPU architecture.
An Apple silicon guest needs a separate ARM64 Home Manager configuration for the full setup.

To stop the guest, exit its shell. Run `multipass stop nix-dev` on the Mac.
To resume work, run `multipass start nix-dev`. Then run `multipass shell nix-dev`.

### When to use another VM

On an existing Linux machine, start with the development shells. A second Linux guest uses additional memory, CPU time and disk space.
Use a separate guest to test a different kernel, system services or a complete operating system installation.
If Linux already runs in a VM, a guest inside it uses nested virtualization.
The procedures in this guide do not require nested virtualization, KVM or a NixOS image.

## Install on Linux

### 1. Check the machine

Run these commands as the account that will use the tools.

```bash
uname -sm
id -un
echo "$HOME"
df -h /
command -v git
nix --version
```

Use Linux on x86-64 or ARM64. If Git or Nix is missing, install it before you continue.
The next commands apply to Ubuntu with systemd and sudo access.

### 2. Install the prerequisites

```bash
sudo apt update
sudo apt install -y git curl xz-utils ca-certificates
```

If `nix --version` already works, skip the Nix installer.
Otherwise, use the [official Nix installer](https://nixos.org/download/). Run it as your usual user.
The installer uses sudo to set up the Nix daemon, build users and the Nix store.

```bash
installer=$(mktemp)
curl --proto '=https' --tlsv1.2 -fsSL https://nixos.org/nix/install -o "$installer" &&
  sh "$installer" --daemon
```

Open a new login session. Check the installation.

```bash
nix --version
systemctl is-active nix-daemon.socket
```

For the multi-user installation, expect a Nix version and an active socket.

### 3. Get the Stage 3 configuration

Use HTTPS on a new machine. The SSH alias `github-personal` belongs to the original host.
Use an empty destination directory. If you already have this checkout, skip the clone and check its revision.

```bash
mkdir -p "$HOME/code/personal"
git clone --branch feat/project-devshells https://github.com/abhishekkarki/nix-config.git "$HOME/code/personal/nix-config"
cd "$HOME/code/personal/nix-config"
git log -1 --oneline
./dev list
```

If the branch no longer exists, clone without `--branch feat/project-devshells`.
For the exact reference version, run the following command in a clean clone.

```bash
git switch --detach 5cefde8370e53b6a3535427f483e93ec5dfa849d
```

A detached checkout is suitable for a test. Create a branch before you commit edits.

### 4. Test the shells

```bash
./dev check
./dev check go
./dev python --command python3 --version
```

Expect `All seven tools passed.`, a successful Go check and Python 3.12.
The launcher enables the required Nix features for each command. It keeps the locked inputs unchanged.
Test only the shells you need to limit downloads. A later run can reuse packages in the Nix store.

**Stop here if you only need development tools.** Continue with [Daily use](#daily-use).
The remaining installation steps change your account settings.

## Set up the user account

### 1. Check the full setup requirements

Use this procedure only on the configured Ubuntu host type. The current scripts check these values.

| Item | Required value |
|---|---|
| CPU | `x86_64` |
| User and home | `creavoice` and `/home/creavoice` |
| Repository | `/home/creavoice/code/personal/nix-config` |
| Dotfiles | `/home/creavoice/dotfiles` |
| Shell | Bash with writable, regular `~/.bashrc` and `~/.profile` files |
| Login files | No readable `~/.bash_profile` or `~/.bash_login` |

For another user, use the development shells. A full setup requires a matching host profile and changes to the script checks.
Do not change your normal account name to pass these checks.

### 2. Protect existing files

Keep your current terminal open. Check the existing configuration and links.

```bash
cd ~/code/personal/nix-config
ls -ld ~/.bashrc ~/.profile ~/.config/{nvim,tmux,lazygit}
cat dotfiles.rev
if [ -d ~/dotfiles ]; then
  git -C ~/dotfiles status --short
  git -C ~/dotfiles rev-parse HEAD
fi
```

Missing application directories are normal on a new account.
Back up local files before activation. A copy of a symbolic link does not include its target.
If `~/dotfiles` exists, confirm that its commit matches `dotfiles.rev`.
If the commits differ, review the changes before you continue.

### 3. Run the bootstrap

Use this command on a new host with HTTPS access to both repositories.

```bash
DOTFILES_URL=https://github.com/abhishekkarki/dotfiles.git ./bootstrap.sh
```

On the original host, you can use `./bootstrap.sh` with the existing SSH alias.
Run the script without sudo. It performs these operations in sequence.

1. Check the account, Git checkout and shell files.
2. Clone missing dotfiles at the recorded commit. Preserve existing local edits.
3. Enable the Nix command interface and flakes for the user if necessary.
4. Build the Home Manager configuration. Check the three link destinations before activation.
5. Install the applications and link their configuration to `~/dotfiles`.
6. Back up each startup file that needs a new initialization block. Append the block once.
7. Start a login shell and run the checks.

The script keeps existing Git hooks and shell settings. It does not install company software.
A new dotfiles clone uses a detached commit. Create a branch in that repository before you edit it.

### 4. Verify a fresh login

Open a second SSH session or terminal. Do not load the configuration manually.

```bash
cd ~/code/personal/nix-config
./verify.sh
type -t git
command -v nvim tmux lazygit fd
readlink -f ~/.config/{nvim,tmux,lazygit}
```

Expect `Login shell and development checks passed.` The applications must resolve through the Nix profile.
Each link must resolve to the matching directory under `~/dotfiles`.
On the work host, expect `function` for Git. A regular Git executable is normal on a personal host.

The check covers aliases, duplicate PATH entries, eleven applications, three links and the default development shell.
It does not test plugin behavior, infrastructure credentials or a running cluster.

## Daily use

### Select a shell

Every shell includes Git and jq. Use the commands below from the configuration repository.
After the full setup, replace `./dev` with `dev` in any project directory.

| Command | Additional tools | Typical task |
|---|---|---|
| `./dev` | Go, Python 3.12, uv, kind, Helm | Work across several projects |
| `./dev go` | Go, gopls, Delve | Build and debug Go code |
| `./dev python` | Python 3.12, uv, Ruff | Run a Python application or check its code |
| `./dev kubernetes` | kind, Helm, yq | Work with cluster manifests |
| `./dev infra` | Ansible Core | Work with infrastructure files |
| `./dev ai` | Python tools, Kubernetes tools, curl | Test an existing inference service |

Install Terraform separately for Terraform work. The infrastructure check requires it on PATH.
Use a version compatible with the project. Nix does not build Terraform in this revision.
Docker and kubectl come from the host. The Kubernetes and AI checks report missing clients but can still pass.
The AI shell does not install models or start an inference server.

### Work in a project

Open the project first. This example assumes that the agent repository already exists.
Use the full launcher path if you skipped Home Manager.

```bash
cd ~/code/work/agent
~/code/personal/nix-config/dev python
```

In the new shell, confirm the directory and check the tools.

```bash
pwd
echo "$NIX_DEV_PROFILE"
python3 --version
ruff --version
exit
```

Expect the original project directory and the profile name `python`. The default shell does not set a profile name.
Use `exit` before you select another profile. To run one command, use the launcher directly.

```bash
~/code/personal/nix-config/dev go --command go version
```

### Use the optional Bash shortcuts

| Shortcut | Action |
|---|---|
| `dev list`, `devcheck` | List shells or check the seven default tools |
| `dev check ai`, `dev check all` | Check one shell or all six shells |
| `nixconfig`, `dots` | Open the configuration directory or the dotfiles directory |
| `personal`, `work` | Open the corresponding directory under `~/code` if it exists |
| `v`, `lg`, `ll`, `lt` | Start Neovim or LazyGit, list files or show a directory tree |
| `hmgen`, `z` | List Home Manager generations or use zoxide |

## Maintenance

### Select the file to change

| Change | Edit | Apply and test |
|---|---|---|
| Named shell | [shells/profiles.nix](shells/profiles.nix) | Reopen the shell. Run `./dev check NAME`. |
| Default shell | [shells/default.nix](shells/default.nix) and its imports | Update [check.sh](check.sh) for new tools. Run `./dev check`. |
| Personal applications | [home/packages.nix](home/packages.nix) | Run `./update.sh` and `./verify.sh`. |
| Bash aliases or PATH | [home/session.bash](home/session.bash) | Run `bash -n home/session.bash` and `./update.sh`. Open a new login session. |
| Application settings | Files in `~/dotfiles` | Restart the application. No Nix rebuild is necessary. |

Stage new Nix files with Git before you evaluate them. Review your changes with `git diff --cached`.
Keep tokens, passwords, private keys and application secrets outside both repositories.

### Apply changes from Git

Check the active branch and local edits first. Use a branch with an upstream.
If you have local changes, save them before you pull.

```bash
cd ~/code/personal/nix-config
git status --short --branch
git pull --ff-only
./dev check
```

For the full setup, compare the dotfiles commit with the pin again. Then run `./update.sh` and `./verify.sh`.
The update script applies the local configuration. It does not pull Git changes, check the dotfiles pin or update package versions.

To change the pin, test the dotfiles. Commit and push them in their own repository first.
Then run these commands from the configuration repository.

```bash
git -C ~/dotfiles rev-parse HEAD > dotfiles.rev
git add dotfiles.rev
git diff --cached -- dotfiles.rev
```

Commit the new pin with the related configuration changes. Other machines need access to that commit.
A Home Manager rollback cannot restore edits inside the external dotfiles repository.

## Troubleshooting

| Symptom | Action |
|---|---|
| `./dev: No such file or directory` | Run the command from the checkout or use the full launcher path. |
| `Permission denied` on a script | Check `git ls-files -s dev bootstrap.sh update.sh verify.sh`. Executable scripts have mode `100755`. |
| Git cannot resolve `github-personal` | Use the HTTPS clone commands. Set `DOTFILES_URL` for a new dotfiles checkout. |
| Bootstrap mentions `feat/home-manager` | This is an old diagnostic. Check for executable `dev`, `flake.lock` and `home/session.bash` on the Stage 3 branch. |
| Home Manager reports a file conflict | Inspect the target. Back up the existing contents before you move a conflicting file. |
| `devcheck` is missing | Open a fresh Bash login. Check both startup files for `nix-config/session.bash`. |
| A manual installation takes priority | Run `type -a nvim tmux lazygit fd`. Check PATH order and run `hash -r` after a change. |
| `Missing host Terraform on PATH` | Check `command -v terraform`. Install the project version or test another profile. |
| Nix reports a dirty Git tree | Review `git status --short`. This warning alone does not indicate a failed build. |
| A new session fails after an update | Keep the old shell open. Run `home-manager generations`. Run the previous generation’s `activate` script from its listed store directory. |

## References

- [Nix installation](https://nixos.org/download/)
- [Nix development shells](https://nix.dev/manual/nix/stable/command-ref/new-cli/nix3-develop)
- [Home Manager](https://github.com/nix-community/home-manager)
- [Ubuntu virtual machines with Multipass](https://ubuntu.com/os/docs/latest/how-to/virtualization/virtual-machines/multipass/)
