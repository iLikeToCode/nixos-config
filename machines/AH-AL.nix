{
  pkgs,
  ...
}:
{
  environment.systemPackages = [ pkgs.discord ];

  hardware.enableRedistributableFirmware = true;

  nixpkgs.overlays = [
    (final: prev: {
      libfprint = prev.libfprint.overrideAttrs (oldAttrs: {
        version = "1.94.10-elanpress";
        src = prev.fetchFromGitHub {
          owner = "filip-rs";
          repo = "libfprint";
          rev = "0ab4821cbb99b9f7701d1f53fa9abb34b9d77959";
          hash = "sha256-1+Jj67Jfg/iCVRSQfwBjWtDurk8wMfojusbicUlOBIw=";
        };
        # Skip upstream unit tests that expect stock swipe-driver behavior
        doCheck = false;
        preCheck = "ninja sync-udev-hwdb";
        checkPhase = "true";
        mesonCheckPhase = "true";
      });
    })
  ];

  services.fprintd.enable = true;
  services.fwupd.enable = true;
  networking.hostName = "AH-AL";
}
