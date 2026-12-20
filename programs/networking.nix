{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    openvpn
  ];
  networking.networkmanager = {
    enable = true;
    plugins = with pkgs; [
      networkmanager-openvpn
    ];
    dns = "systemd-resolved";
  };
  services.tailscale.enable = true;
  services.resolved.enable = true;
  networking.firewall = {
    enable = true;
    extraInputRules = ''
      udp sport 10024 accept
    '';
    trustedInterfaces = [ "tailscale0" ];
    checkReversePath = "loose";
  };
  networking.nftables.enable = true;
}
