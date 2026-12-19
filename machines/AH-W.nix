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

  # XRDP needs an X11 session. Local Plasma runs on Wayland.
  services.xrdp = {
    enable = true;
    defaultWindowManager = "${pkgs.icewm}/bin/icewm-session";
  };
  services.openssh.enable = true;

  systemd.targets.sleep.enable = false;
  systemd.targets.suspend.enable = false;
  systemd.targets.hibernate.enable = false;
  systemd.targets.hybrid-sleep.enable = false;

  boot.kernelModules = [ "sg" ];

  networking.hostName = "AH-W";
}
