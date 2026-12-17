{ pkgs }:
let
  tools = (with pkgs; [ git jq python312 uv ])
    ++ (import ./golang.nix { inherit pkgs; })
    ++ (import ./kubernetes.nix { inherit pkgs; });
in
pkgs.mkShellNoCC {
  packages = tools;
  NIX_DEV_TOOLS = pkgs.lib.makeBinPath tools;
}

