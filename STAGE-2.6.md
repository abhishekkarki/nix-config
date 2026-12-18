# Ubuntu bootstrap

Copy these scripts into the root of nix-config on feat/home-manager. Run chmod +x bootstrap.sh update.sh verify.sh. Run ./verify.sh first on an existing setup. Run ./bootstrap.sh to set up or reconcile a host. Apply future tracked changes with ./update.sh and then ./verify.sh. Stage new Nix files with git add before building.

## Fresh host

Use 64-bit x86 Ubuntu with Bash, Git, multi-user Nix and a regular account named creavoice with /home/creavoice as its home. Use the existing GitHub SSH alias or substitute authenticated HTTPS for both repositories. The scripts do not install Nix, create accounts, copy SSH keys or set up employer services. Confirm that the bootstrap changes have been pushed before cloning.

```bash
mkdir -p ~/code/personal
git clone -b feat/home-manager github-personal:abhishekkarki/nix-config.git ~/code/personal/nix-config
cd ~/code/personal/nix-config
./bootstrap.sh
```

For HTTPS dotfiles, use DOTFILES_URL=https://github.com/abhishekkarki/dotfiles.git ./bootstrap.sh. The script reuses existing checkouts and preserves local changes. If a target conflicts, inspect it before trying again. Only missing startup hooks are appended, with backups beside the original files. The script may append the Nix features setting to the user nix.conf.

The Nix lock pins package inputs. For repeatable dotfiles, review and commit desired dotfile changes in their own repository and push them first. In nix-config, record the published revision with git -C ~/dotfiles rev-parse HEAD > dotfiles.rev and commit dotfiles.rev. Bootstrap uses that revision on a fresh checkout. Without this file the remote default branch is used. Uncommitted plugin changes are local only.

Verify from a new SSH session with devcheck and type -t git. On the work host, expect function. A clean personal host may report file. The scripts do not validate plugin behavior, Docker or Kubernetes.
