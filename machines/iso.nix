{ lib, pkgs, ... }:
{
  imports = [ ../programs/cachix.nix ];
  environment.systemPackages = [ pkgs.git pkgs.curl ];
  services.getty.autologinUser = lib.mkForce "root";
  hardware.enableRedistributableFirmware = true;
  networking.networkmanager.enable = true;
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  environment.etc."setup.sh" = {
    source = ../setup.sh;
    mode = "0755";
  };
  programs.bash.interactiveShellInit = ''
    if [[ $(tty) == /dev/tty1 && ! -e /run/installer-started ]]; then
      touch /run/installer-started
      echo "Network interfaces and addresses"
      ${pkgs.iproute2}/bin/ip a
      echo "Run nmtui to connect Wi-Fi. Run /etc/setup.sh to retry."
      read -rp "Open network settings first? [y/N] " wifi
      if [[ $wifi == [yY] ]]; then nmtui; fi
      /etc/setup.sh
    fi
  '';
}
