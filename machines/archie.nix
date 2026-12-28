{
  config,
  lib,
  pkgs,
  self,
  nixpkgs-unstable,
  ...
}:
let
  unstable = import nixpkgs-unstable {
    system = pkgs.stdenv.hostPlatform.system;
    config.allowUnfree = true;
  };
in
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
      size = 16 * 1024; # MiB
    }
  ];

  boot.loader.systemd-boot.enable = false;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.lanzaboote = {
    enable = true;
    pkiBundle = "/var/lib/sbctl";
    autoGenerateKeys.enable = true;
    autoEnrollKeys.enable = false;
  };

  # The installer can boot unsigned once. Sign with the new key immediately
  # after generation, without modifying firmware enrollment.
  systemd.services.generate-sb-keys = {
    unitConfig.RequiresMountsFor = "/boot";
    serviceConfig.ExecStartPost = config.boot.loader.external.installHook;
  };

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

  # Keep local configuration changes until the next manual rebuild.
  system.autoUpgrade.enable = false;

  programs.nh = {
    enable = true;

    clean = {
      enable = true;
      extraArgs = "--keep 3";
    };
  };

  users.users.archie = {
    uid = 1000;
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
    sbctl
    (writeShellApplication {
      name = "enroll-secure-boot";
      runtimeInputs = [ sbctl coreutils sbsigntool util-linux ];
      text = ''
        fail() { echo "$*" >&2; exit 1; }
        [[ $EUID == 0 ]] || fail "Run sudo enroll-secure-boot"
        mode=/sys/firmware/efi/efivars/SetupMode-8be4df61-93ca-11d2-aa0d-00e098032b8c
        [[ -r $mode && $(od -An -tu1 -j4 -N1 "$mode" | tr -d ' ') == 1 ]] ||
          fail "Firmware is not in Secure Boot Setup Mode. No changes made."
        mountpoint -q /boot || fail "EFI partition is not mounted."
        cert=/var/lib/sbctl/keys/db/db.pem
        [[ -s $cert ]] || fail "Check systemctl status generate-sb-keys"
        for image in /boot/EFI/systemd/systemd-bootx64.efi /boot/EFI/Linux/nixos-generation-*.efi; do
          [[ -f $image ]] || fail "Missing boot image $image"
          sbverify --cert "$cert" "$image" ||
            fail "Cannot verify $image. Rebuild the boot configuration before enrolling."
        done
        sbctl status
        echo "This writes your local and Microsoft Secure Boot keys to UEFI."
        read -rp "Type ENROLL to proceed: " reply
        [[ $reply == ENROLL ]] || fail "Cancelled."
        sbctl enroll-keys --microsoft
        echo "Reboot and check sudo sbctl status."
      '';
    })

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
    zed-editor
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
    unstable.qlcplus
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
    pavucontrol
    pciutils
    ripgrep
    seahorse
    usbutils
    vim
    wget

    wl-clipboard
    jellyfin-desktop
    intellij-idea
    self.packages.x86_64-linux.mixing-station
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
