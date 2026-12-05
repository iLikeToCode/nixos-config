{
  description = "iLikeToCode's NixOS config";
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager.url = "github:nix-community/home-manager/release-26.11";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    flake-utils.url = "github:numtide/flake-utils";
    nixos-hardware.url = "github:NixOS/nixos-hardware/master";
    codex-cli-nix.url = "github:sadjow/codex-cli-nix";
    lanzaboote = {
      url = "github:nix-community/lanzaboote/v1.2.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };
  outputs =
    { self, nixpkgs, home-manager, flake-utils, nixos-hardware, codex-cli-nix, lanzaboote, ... }@attrs:
    let
      eachSystem = nixpkgs.lib.genAttrs [ "x86_64-linux" ];

      nixosConfigsForSystem = system:
        nixpkgs.lib.mapAttrs
          (_: cfg: cfg.config.system.build.toplevel)
          (nixpkgs.lib.filterAttrs
            (_: cfg: cfg.pkgs.stdenv.hostPlatform.system == system)
            self.nixosConfigurations);
    in
    {
      nixosConfigurations = {
        ah-w = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = attrs;
          modules = [
            ./machines/AH-W.nix
            home-manager.nixosModules.home-manager {
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = false;
              home-manager.users.archie = { pkgs, lib, config, osConfig, ... }: {
                imports = [
                  ./home-manager/archie.nix
                  ./programs/desktop/i3-config.nix
                ];
              };
            }
          ];
        };
        ah-l = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = attrs;
          modules = [
            nixos-hardware.nixosModules.dell-latitude-5490
            ./machines/AH-L.nix
            home-manager.nixosModules.home-manager {
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = false;
              home-manager.users.archie = { pkgs, lib, config, osConfig, ... }: {
                imports = [
                  ./home-manager/archie.nix
                  ./programs/desktop/i3-config.nix
                ];
              };
            }
          ];
        };
        hydra = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = attrs;
          modules = [
            ./machines/hydra.nix
          ];
        };
        hydra-disklabel-hydra = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = attrs;
          modules = [
            ./machines/hydra-disklabel-hydra.nix
          ];
        };
        iso = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = attrs;
          modules = [
            "${nixpkgs}/nixos/modules/installer/cd-dvd/installation-cd-base.nix"
            ./machines/iso.nix
          ];
        };
      };
      
      legacyPackages = eachSystem (system:
        import ./. {
          pkgs = import nixpkgs {
            inherit system;
          };
          lib = nixpkgs.lib;
          flat = false;
          inherit attrs;
        }
      );

      packages = eachSystem (system:
        let
          pkgs = import nixpkgs {
            inherit system;
            config.allowUnfree = true;
          };
        in
        import ./. {
          inherit pkgs;
          lib = nixpkgs.lib;
          flat = true;
          inherit attrs;
        } // {
          python-env = pkgs.callPackage ./programs/apps/python-env.nix {};
        }
      );

      hydraJobs = {
        packages = self.packages;
        configs = eachSystem (system:
          nixosConfigsForSystem system
        );
        images = eachSystem (system:
          let
            pkgs = import nixpkgs {
              inherit system;
              config.allowUnfree = true;
            };
            lib = pkgs.lib;
          in
          lib.optionalAttrs (system == "x86_64-linux") {
            iso = self.nixosConfigurations.iso.config.system.build.isoImage;
          }
        );
      };
    };
}
