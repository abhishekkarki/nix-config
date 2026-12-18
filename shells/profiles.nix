{ pkgs }:
let
  common = { inherit (pkgs) git jq; };
  python = { python3 = pkgs.python312; inherit (pkgs) uv ruff; };
  kubernetes = {
    inherit (pkgs) kind;
    helm = pkgs.kubernetes-helm;
    yq = pkgs.yq-go;
  };
  profiles = {
    go = { inherit (pkgs) go gopls; dlv = pkgs.delve; };
    inherit python kubernetes;
    infra = { inherit (pkgs) ansible; };
    ai = python // kubernetes // { inherit (pkgs) curl; };
  };
  makeShell = name: extra:
    let
      tools = common // extra;
      packages = builtins.attrValues tools;
    in pkgs.mkShellNoCC {
      inherit packages;
      NIX_DEV_PROFILE = name;
      NIX_DEV_TOOLS = pkgs.lib.makeBinPath packages;
      NIX_DEV_COMMANDS = builtins.concatStringsSep " " (builtins.attrNames tools);
    };
in
builtins.mapAttrs makeShell profiles // {
  default = import ./default.nix { inherit pkgs; };
}
