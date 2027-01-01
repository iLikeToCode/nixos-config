{
  pkgs,
  ...
}:
{
  environment.systemPackages = [ pkgs.discord ];

  hardware.enableRedistributableFirmware = true;

  systemd.targets.suspend.enable = false;

  boot.kernelParams = [
    "acpi_enforce_resources=lax"
    "i915.enable_dc=0"

    "pcie_aspm=off"
  ];

  boot.extraModprobeConfig = ''
    options snd-hda-intel model=mute-led-gpio

    options iwlwifi power_save=0
    options iwlwifi uapsd_disable=1
  '';

  networking.hostName = "AH-L";
}
