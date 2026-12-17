# nix-config

Use one toolset from any project directory on x86-64 or ARM64 Linux.
The shell provides Git, jq, Go, Python 3.12, uv, kind and Helm.
It leaves Docker, kubectl, SSH keys and cluster credentials on the host.
Use a kubectl client within one minor version of your API server.

## First use on Ubuntu 24.04

Install Git and curl if needed. If Nix is absent, use the [official Linux installer](https://nixos.org/download/).

```bash
sudo apt update
sudo apt install -y git curl unzip
curl -fsSL https://nixos.org/nix/install -o /tmp/install-nix.sh
sh /tmp/install-nix.sh --daemon
```

Open a new SSH session. Check with `nix --version`.
Extract the archive into ~/code/personal or clone your GitHub repo there.
Run the following commands as your normal user.

```bash
cd ~/code/personal/nix-config
chmod +x dev
./dev check
./dev
```

The first run downloads packages. The check runs seven version commands using only the selected tools.
Type `exit` to leave. The wrapper enables flakes for this command only.

## Publish once

Create an empty GitHub repository named nix-config. Set up your personal GitHub SSH key first.
Verify that abhishekkarki is your personal account.

```bash
git init -b main
git add README.md .gitignore dev check.sh flake.nix flake.lock
git diff --cached --stat
git var GIT_AUTHOR_IDENT
git commit -m "Pin Linux development tools with Nix"
git remote add origin git@github.com:abhishekkarki/nix-config.git
git push -u origin main
```

Check the author before committing. For separate work and personal identities, use repository-local git config user.name and user.email as needed.
Keep private keys, tokens and work configuration outside this repository.

## Use on another machine

Install Git and Nix first. Use your actual repository address.

```bash
mkdir -p ~/code/personal
git clone git@github.com:abhishekkarki/nix-config.git ~/code/personal/nix-config
~/code/personal/nix-config/dev check
```

Run `~/code/personal/nix-config/dev` from any project. Your current directory stays the same.
For a single command, use `~/code/personal/nix-config/dev --command go version`.
Compare `git rev-parse HEAD` inside each nix-config clone and compare the check output.
The shell inherits your host environment. Project virtual environments and Go toolchain selection can change active versions.
Keep project dependency files such as uv.lock and go.sum with their own projects.

## Maintain the environment

Edit the package lists under shells/. Stage new files with git add before running Nix. Update check.sh when the tool list changes.
To refresh the pinned package set intentionally, run these commands inside nix-config.

```bash
nix --extra-experimental-features 'nix-command flakes' flake update nixpkgs
./dev check
git diff -- flake.lock
```

Commit tested changes and push them. On the other machine, run `git pull --ff-only` inside nix-config and repeat the check.
For an older setup, use `git switch --detach COMMIT_ID` in a clean clone. Return with `git switch main`.

## Stage 1 scope

The flake imports shells/default.nix. It combines the Go and Kubernetes lists with Git, jq, Python and uv. All seven tools are available together.
The host directories document future targets. The modules and home files are empty Nix modules for later stages. No macOS or bootable NixOS configuration is active.

Check the working directory and tool selection from any project.

```bash
pwd
~/code/personal/nix-config/dev
pwd
command -v go
exit
```

Both directories should match. Go should resolve under /nix/store.
For a fresh checkout test after pushing, run the following in Bash.

```bash
testdir=$(mktemp -d)
git clone git@github.com:abhishekkarki/nix-config.git "$testdir/nix-config"
"$testdir/nix-config/dev" check
```

This tests the committed files. To confirm portability, repeat on a second Linux machine with Nix.

