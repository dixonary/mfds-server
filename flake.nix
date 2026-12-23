{
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
  inputs.flake-utils.url = "github:numtide/flake-utils";

  outputs = { nixpkgs, flake-utils, self, ... } : (flake-utils.lib.eachDefaultSystem (system: let
      pkgs = nixpkgs.legacyPackages.${system};
    in {
      packages = rec {
        mfds-server = pkgs.haskellPackages.callPackage ./nix/default.nix { };
        frontend = pkgs.callPackage ./nix/frontend.nix { };

        default = mfds-server;
      };
    }
  )) // {
    nixosModules.default = import ./nix/module.nix;
  };
}
