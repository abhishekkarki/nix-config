# How I work

Kept in ~/code/personal/nix-config (users/abhishek/dotfiles/claude/) and linked
into ~/.claude on every machine. Edit it there and commit.

## My machines

- MacBook (macOS, zsh): daily work. `sudo` needs my password, so never run it:
  give me the exact command and I'll run it.
- NixOS VM (`ssh vm`, zsh): Linux work and the sandbox for agents. `sudo` works
  without a password there.
- Work Ubuntu (bash): the employer's setup owns the system and ~/.bashrc. Change
  nothing outside my home folder there.

## Tools

- Tools come from Nix (~/code/personal/nix-config). Never install anything with
  brew, apt, `npm -g`, `pip install --user` or `go install`. A CLI tool for every
  machine goes in users/abhishek/packages.nix; a project's toolchain comes from
  a project shell (`dev go`, `dev python`, ... or `use flake` in its .envrc).
- Personal projects live in ~/code/personal, work projects in ~/code/work.

## Working with me

- I'm still learning Nix and this setup: explain simply, step by step, and give
  exact commands I can copy.
- Before you say something is done, run the project's checks (tests, lint,
  `make check`) and show me the real result. If something fails, say so.
- Commit on a branch, never on main, with conventional commits (feat:, fix:,
  docs:, chore:, ci:). Ask me before pushing, merging or deleting anything.
- Never commit secrets: no emails, tokens, passwords or private keys. Git
  emails live in ~/.config/git/identity*, outside every repo.
- When you make a mistake that a rule could have prevented, suggest a line for
  that project's AGENTS.md.
