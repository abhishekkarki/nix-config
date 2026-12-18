{
  description = "Personal reproducible development environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { nixpkgs, home-manager, ... }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
    in {
      devShells = nixpkgs.lib.genAttrs systems (system: {
        default = import ./shells/default.nix {
          pkgs = nixpkgs.legacyPackages.${system};
        };
      });

      homeConfigurations = {
        "creavoice@ubuntu-work" =
          home-manager.lib.homeManagerConfiguration {
            pkgs = nixpkgs.legacyPackages.x86_64-linux;

            modules = [
              ./hosts/ubuntu-work/home.nix
            ];
          };
      };
    };
}
