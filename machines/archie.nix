{
  config,
  lib,
  pkgs,
  self,
  nixpkgs-unstable,
  ...
}:
{
  imports = [
    ../hardware/generic.nix
    ../programs/apps/firefox.nix
    ../programs/apps/vscode.nix
    ../programs/desktop/kde.nix
    ../programs/git.nix
    ../programs/zsh.nix
    ../programs/virtualisation.nix
    ../programs/networking.nix
    ../programs/cachix.nix
    ../programs/apps/codex.nix
  ];

  services.logind.settings.Login.HandlePowerKey = "hibernate";

  boot.binfmt.emulatedSystems = [ "aarch64-linux" ];
  boot.binfmt.registrations."aarch64-linux".fixBinary = true;

  swapDevices = [
    {
      device = "/swapfile";
      size = 16 * 1024;
    }
  ];

  services.printing = {
    enable = true;
    drivers = with pkgs; [
      cups-filters
      cups-browsed
    ];
  };

  fileSystems."/home/archie/share" = {
    device = "//132.145.48.53/archie";
    fsType = "cifs";

    options = [
      "_netdev"
      "credentials=/etc/samba/media.creds"
      "iocharset=utf8"
      "uid=1000"
      "gid=1000"
      "vers=3.1.1"
      "nofail"
      "x-systemd.automount"
    ];
  };

  system.autoUpgrade = {
    enable = true;
    flake = "git+https://github.com/iLikeToCode/nixos-config#${lib.toLower config.networking.hostName}";
    dates = "03:00";
  };

  programs.nh = {
    enable = true;

    clean = {
      enable = true;
      extraArgs = "--keep 3";
    };
  };

  users.users.archie = {
    description = "Archie Hurst";
    isNormalUser = true;
    extraGroups = [
      "dialout"
      "networkmanager"
      "wheel"
      "disk"
      "storage"
    ];
  };

  hardware.bluetooth.enable = true;
  hardware.bluetooth.powerOnBoot = true;

  nixpkgs.config.allowUnfree = true;
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];
  nix.settings.trusted-users = [ "archie" ];

  time.timeZone = "Europe/London";
  i18n.defaultLocale = "en_GB.UTF-8";
  console = {
    font = "Lat2-Terminus16";
    keyMap = lib.mkForce "uk";
    useXkbConfig = true;
  };

  environment.systemPackages = with pkgs; [
    # Development
    arduino-cli
    arduino-ide
    dotnet-sdk_9
    dotnet-sdk_10
    nodejs
    ollama
    opencode
    pnpm
    rust-analyzer
    rustup
    self.packages.x86_64-linux.mongodb-compass
    self.packages.x86_64-linux.python-env

    # Communication and productivity
    element-desktop
    freeplane
    libreoffice
    p3x-onenote
    slack
    teams-for-linux
    telegram-desktop
    whatsapp-electron

    # Design, media and games
    blender
    davinci-resolve
    lorien
    nixpkgs-unstable.legacyPackages.x86_64-linux.qlcplus
    openscad
    prismlauncher
    spotifywm
    vlc
    wine64Packages.full
    xournalpp

    # Networking and remote access
    cifs-utils
    proton-vpn
    trayscale
    virt-viewer

    # System and device tools
    btop
    idevicerestore
    ifuse
    libimobiledevice
    ifuse
    pavucontrol
    pciutils
    ripgrep
    seahorse
    usbutils
    vim
    wget
    
    wl-clipboard
    jellyfin-desktop
    intellij-idea-oss
  ];

  environment.variables = {
    RUSTICL_ENABLE = "radeonsi";
  };
  hardware.graphics = {
    enable = true;
    extraPackages = with pkgs; [
      mesa.opencl # Enables Rusticl (OpenCL) support
    ];
  };

  services.usbmuxd = {
    enable = true;
    package = pkgs.usbmuxd2;
  };

  services.udev.extraRules = ''
    SUBSYSTEM=="usb", ATTR{idVendor}=="0403", ATTR{idProduct}=="6001", MODE="0666"
  '';

  networking.firewall.allowedUDPPorts = [ 6454 ];
  networking.firewall.allowedTCPPorts = [ 9999 ];

  system.stateVersion = "26.05";
}
