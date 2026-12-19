{
  description = "iLikeToCode's NixOS config";
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager.url = "github:nix-community/home-manager/release-26.11";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    nixos-hardware.url = "github:NixOS/nixos-hardware/master";
    codex-cli-nix.url = "github:sadjow/codex-cli-nix";
    lanzaboote = {
      url = "github:nix-community/lanzaboote/v1.2.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{
      nixpkgs,
      home-manager,
      nixos-hardware,
      ...
    }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfree = true;
      };

      mkDesktop =
        modules:
        nixpkgs.lib.nixosSystem {
          inherit system;
          specialArgs = inputs;
          modules = [
            ./machines/archie.nix
            home-manager.nixosModules.home-manager
            {
              home-manager.useGlobalPkgs = true;
              home-manager.users.archie = import ./home-manager/archie.nix;
            }
          ]
          ++ modules;
        };
    in
    {
      nixosConfigurations = {
        ah-w = mkDesktop [ ./machines/AH-W.nix ];
        ah-l = mkDesktop [
          nixos-hardware.nixosModules.dell-latitude-5490
          ./machines/AH-L.nix
        ];
        iso = nixpkgs.lib.nixosSystem {
          inherit system;
          modules = [
            "${nixpkgs}/nixos/modules/installer/cd-dvd/installation-cd-base.nix"
            ./machines/iso.nix
          ];
        };
      };

      legacyPackages.${system} = import ./. { inherit pkgs; };
      packages.${system} = inputs.self.legacyPackages.${system} // {
        python-env = pkgs.callPackage ./programs/apps/python-env.nix { };
      };
      formatter.${system} = pkgs.nixfmt;
    };
}
