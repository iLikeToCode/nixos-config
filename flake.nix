{
  description = "iLikeToCode's NixOS config";
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager.url = "github:nix-community/home-manager/release-26.11";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    nixos-hardware.url = "github:NixOS/nixos-hardware/master";
    codex-cli-nix.url = "github:sadjow/codex-cli-nix";
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    plasma-manager = {
      url = "github:nix-community/plasma-manager";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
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
            inputs.lanzaboote.nixosModules.lanzaboote
            home-manager.nixosModules.home-manager
            {
              home-manager.sharedModules = [ inputs.plasma-manager.homeModules.plasma-manager ];
              home-manager.useGlobalPkgs = true;
              home-manager.users.archie = import ./home-manager/archie.nix;
            }
          ]
          ++ modules;
        };
    in
    {
      nixosConfigurations = {
        ah-al = mkDesktop [ ./machines/AH-AL.nix ];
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

      checks.${system} = {
        installer = pkgs.runCommand "check-installer" { } ''
          bash -n ${./setup.sh}
          bash -n ${./setuppt2.sh}
          touch "$out"
        '';
        hosts = pkgs.writeText "desktop-derivations" (builtins.concatStringsSep "\n"
          (map (host: builtins.seq inputs.self.nixosConfigurations.${host}.config.system.build.toplevel.drvPath host)
            [ "ah-w" "ah-l" "ah-al" ]));
        disk = (nixpkgs.lib.nixosSystem {
          inherit system;
          modules = [
            inputs.disko.nixosModules.disko
            (import ./installer/disk.nix { device = "/dev/vda"; })
            { system.stateVersion = "26.05"; }
          ];
        }).config.system.build.diskoScript;
      };

      legacyPackages.${system} = import ./. { inherit pkgs; };
      packages.${system} = inputs.self.legacyPackages.${system} // {
        mixing-station = (import inputs.nixpkgs-unstable {
          inherit system;
          config.allowUnfree = true;
        }).mixing-station.overrideAttrs (final: _: {
          # The upstream 3.3.0 archive no longer matches the nixpkgs hash.
          version = "3.3.1";
          src = pkgs.fetchzip {
            name = "mixing-station-pc-${final.version}.zip";
            url = "https://mixingstation.app/backend/api/web/download/archive/mixing-station-pc/update/${final.version}";
            extension = "zip";
            stripRoot = false;
            hash = "sha256-ltx5JgMBmdBCBzNTrrBwMBQTTtlOKruA4/kU6g+PRQI=";
          };
        });
        disko = inputs.disko.packages.${system}.disko;
        python-env = pkgs.callPackage ./programs/apps/python-env.nix { };
      };
      formatter.${system} = pkgs.nixfmt;
    };
}
