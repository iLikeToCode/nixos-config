{ pkgs, lib, self, lanzaboote, ... }:
{
  imports = [
    ./archie.nix
    ../programs/apps/discord.nix
    ../programs/desktop/i3.nix
    lanzaboote.nixosModules.lanzaboote
  ];

  environment.systemPackages = [ pkgs.sbctl ];

  boot.loader.systemd-boot.enable = false;

  boot.lanzaboote = {
    enable = true;
    pkiBundle = "/var/lib/sbctl";
  };
  boot.loader.efi.canTouchEfiVariables = true;

  networking.nat.enable = true;
  networking.nat.externalInterface = "enp5s0";

  system.autoUpgrade.flake = lib.mkForce "git+https://github.com/iLikeToCode/nixos-config#ah-w";

  services.xrdp.enable = true;
  services.xrdp.defaultWindowManager = "i3";
  services.openssh.enable = true;

  systemd.targets.sleep.enable = false;
  systemd.targets.suspend.enable = false;
  systemd.targets.hibernate.enable = false;
  systemd.targets.hybrid-sleep.enable = false;

  boot.kernelModules = [ "sg" ];

  services.autorandr = {
    enable = true;
    profiles = {
      desktop3 = {
        fingerprint = {
          DP-1 = "00ffffffffffff0026cd9f613534363014220104a5351e783b46c5ad5147a7240c5054bfef00d1cf818081c0814081009500b300714f023a801871382d40582c45000f282100001e000000fd0030b4fafa2b010a202020202020000000fc00504c32343730480a2020202020000000ff003132333934343230303036343501d6020326f150013f0302044e90401f1312110f0e1e1d2309070783010000681a0000010130b4005a8780a070384d40302035000f282100001ea49c80a070385940302035000f282100001e5ea480a070382d40302028000f282100001e000000000000000000000000000000000000000000000000000000000000000000000068";
          DP-2 = "00ffffffffffff00410c2909b81900001e1f0104a5351e783ba631a855519d250f5054bfef00d1c0b30095008180814081c001010101023a801871382d40582c45000f282100001e000000ff005a563032313330303036353834000000fc0050484c203234314238510a2020000000fd00304c555512010a20202020202001ef02031ef14b901f051404130312021101230907078301000065030c0010008c0ad08a20e02d10103e96000f2821000018011d007251d01e206e2855000f282100001e8c0ad08a20e02d10103e96000f28210000188c0ad090204031200c4055000f28210000182a4480a070382740302035000f282100001a00000000000000b9";
          HDMI-1 = "00ffffffffffff0006b3f22251030000021d010380301b782aebf5a656519c26105054bfef00d1c0b30095008180814081c0714f0101023a801871382d40582c4500dc0c1100001e000000ff004b314c4d544a3030303834390a000000fd00324c1e5011000a202020202020000000fc00415355532056413232390a20200110020322714f0102031112130414050e0f1d1e1f90230917078301000065030c0010008c0ad08a20e02d10103e9600dc0c11000018011d007251d01e206e285500dc0c1100001e011d00bc52d01e20b8285540dc0c1100001e8c0ad090204031200c405500dc0c1100001800000000000000000000000000000000000000000035";
        };

        config = {
          DP-3.enable = false;

          HDMI-1 = {
            enable = true;
            crtc = 0;
            position = "0x0";
            mode = "1920x1080";
            rate = "60.00";
            gamma = "1.0:0.909:0.833";
          };

          DP-1 = {
            enable = true;
            crtc = 2;
            primary = true;
            position = "1920x0";
            mode = "1920x1080";
            rate = "179.82";
            gamma = "1.0:0.909:0.833";
          };

          DP-2 = {
            enable = true;
            crtc = 1;
            position = "3840x0";
            mode = "1920x1080";
            rate = "60.00";
            gamma = "1.0:0.909:0.833";
          };
        };
      };
      desktop2 = {
        fingerprint = {
          DP-1 = "00ffffffffffff0026cd9f613534363014220104a5351e783b46c5ad5147a7240c5054bfef00d1cf818081c0814081009500b300714f023a801871382d40582c45000f282100001e000000fd0030b4fafa2b010a202020202020000000fc00504c32343730480a2020202020000000ff003132333934343230303036343501d6020326f150013f0302044e90401f1312110f0e1e1d2309070783010000681a0000010130b4005a8780a070384d40302035000f282100001ea49c80a070385940302035000f282100001e5ea480a070382d40302028000f282100001e000000000000000000000000000000000000000000000000000000000000000000000068";
          DP-2 = "00ffffffffffff00410c2909b81900001e1f0104a5351e783ba631a855519d250f5054bfef00d1c0b30095008180814081c001010101023a801871382d40582c45000f282100001e000000ff005a563032313330303036353834000000fc0050484c203234314238510a2020000000fd00304c555512010a20202020202001ef02031ef14b901f051404130312021101230907078301000065030c0010008c0ad08a20e02d10103e96000f2821000018011d007251d01e206e2855000f282100001e8c0ad08a20e02d10103e96000f28210000188c0ad090204031200c4055000f28210000182a4480a070382740302035000f282100001a00000000000000b9";
        };

        config = {
          DP-3.enable = false;
          HDMI-1.enable = false;
          
          DP-1 = {
            enable = true;
            crtc = 2;
            primary = true;
            position = "1920x0";
            mode = "1920x1080";
            rate = "179.82";
            gamma = "1.0:0.909:0.833";
          };

          DP-2 = {
            enable = true;
            crtc = 1;
            position = "3840x0";
            mode = "1920x1080";
            rate = "60.00";
            gamma = "1.0:0.909:0.833";
          };
        };
      };
    };
    hooks = {
      postswitch = {
        #"notify-i3" = "DISPLAY=:0 ${pkgs.i3}/bin/i3-msg restart";
      };
    };
  };

  networking.hostName = "AH-W";
}
