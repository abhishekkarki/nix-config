# Shared Git behaviour. Identities stay out of this public repo: each machine
# keeps them in untracked files that git includes.
#
#   ~/.config/git/identity       default identity (personal)
#   ~/.config/git/identity-work  used for repositories under ~/code/work/
#
# Create them once per machine, for example:
#   git config --file ~/.config/git/identity user.email you@example.com
{ config, ... }:

let
  gitDir = "${config.xdg.configHome}/git";
in
{
  programs.git = {
    enable = true;

    includes = [
      { path = "${gitDir}/identity"; }
      {
        path = "${gitDir}/identity-work";
        condition = "gitdir:~/code/work/";
      }
    ];

    settings = {
      user.name = "abhishek karki";
      init.defaultBranch = "main";
      pull = {
        ff = "only";
        rebase = false;
      };
      push.autoSetupRemote = true;
      fetch.prune = true;
      rerere.enabled = true;
      diff.algorithm = "histogram";
      merge.conflictStyle = "zdiff3";
    };

    ignores = [
      ".DS_Store"
      ".direnv/"
      "*.swp"
    ];
  };
}
