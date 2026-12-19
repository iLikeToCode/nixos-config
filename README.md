# NixOS configuration

AH-W (workstation) and AH-L (Dell Latitude 5490) share KDE Plasma 6, SDDM,
and Home Manager. Local sessions use Wayland. AH-W uses IceWM for XRDP
because the remote session needs X11.

Shared settings live in `machines/archie.nix`, desktop settings in
`programs/desktop/kde.nix`, and host overrides in `machines/AH-W.nix`
and `machines/AH-L.nix`.

## Check and apply

Run `nix flake check --no-build` to evaluate both hosts and the installer.
Use the matching host name to prepare the next boot.

```sh
sudo nixos-rebuild boot --flake .#ah-w
# On the laptop, use .#ah-l instead.
```

Reboot when ready. Automatic upgrades use the remote GitHub flake at
03:00, so local changes need to reach the remote to persist across upgrades.

## Installer

Build with `nix build .#nixosConfigurations.iso.config.system.build.isoImage`.
The installer can repartition and format the selected drive.
