{ pkgs, lanzaboote, ... }:
{
  imports = [
    lanzaboote.nixosModules.lanzaboote
  ];

  environment.systemPackages = [
    pkgs.sbctl
    pkgs.discord
  ];

  boot.loader.systemd-boot.enable = false;

  boot.lanzaboote = {
    enable = true;
    pkiBundle = "/var/lib/sbctl";
  };
  boot.loader.efi.canTouchEfiVariables = true;

  networking.nat.enable = true;
  networking.nat.externalInterface = "enp5s0";

  boot.kernelModules = [ "sg" ];

  networking.hostName = "AH-W";
}
