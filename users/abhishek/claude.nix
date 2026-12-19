# Claude Code on every machine, with my instructions and settings kept in this
# repo. Like nvim, the files are linked into the checkout, so edits made by
# hand or by Claude (/permissions, /config) land in Git and reach every machine.
{ config, inputs, lib, pkgs, ... }:

let
  # Claude Code ships almost daily and the release branch lags by months, so it
  # alone comes from nixos-unstable. Everything else stays on the release.
  unstable = import inputs.nixpkgs-unstable {
    inherit (pkgs.stdenv.hostPlatform) system;
    config.allowUnfreePredicate = p: lib.getName p == "claude-code";
  };

  dir = "${config.my.repoPath}/users/abhishek/dotfiles/claude";
  link = path: config.lib.file.mkOutOfStoreSymlink "${dir}/${path}";
in
{
  options.my.agentSandbox = lib.mkOption {
    type = lib.types.bool;
    default = false;
    description = ''
      This machine is a disposable sandbox (the VM): adds `claude-free`, which
      runs Claude Code without permission prompts. Never on the Mac or at work.
    '';
  };

  config = {
    home.packages = [ unstable.claude-code ];

    home.file.".claude/CLAUDE.md".source = link "CLAUDE.md";
    home.file.".claude/settings.json".source = link "settings.json";

    home.shellAliases = lib.mkIf config.my.agentSandbox {
      claude-free = "claude --dangerously-skip-permissions";
    };
  };
}
