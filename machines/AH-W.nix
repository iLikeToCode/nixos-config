{ pkgs, ... }:
{
  environment.systemPackages = [ pkgs.discord ];

  networking.nat.enable = true;
  networking.nat.externalInterface = "enp5s0";

  boot.kernelModules = [ "sg" ];

  networking.hostName = "AH-W";
}
