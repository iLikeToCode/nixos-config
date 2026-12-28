# Archie's NixOS desktops

AH-W, AH-L (Dell Latitude 5490) and AH-AL share Plasma 6, Home Manager,
plasma-manager, Zed, VS Code and Lanzaboote. AH-AL also enables fprintd and fwupd.
Plasma uses Breeze Dark and Ctrl+Alt+T opens Konsole.

## Existing dual-boot AH-W

Keep the existing partitions and 16 GiB swapfile. Use this target from the checkout.

```sh
nix flake check
sudo nixos-rebuild boot --flake .#ah-w
```

Reboot when ready. All three desktops use the same swapfile configuration.
Rebuilding a desktop does not run Disko. Automatic GitHub upgrades are disabled.
Update the checkout and rebuild manually. Back up the system and firmware keys
before changing boot settings.

## Fresh install

**The installer erases the entire selected disk, including other operating systems.**
Use a UEFI machine, a separate installer USB and a working Internet connection.
Boot with Secure Boot disabled for installation and the first boot.

1. Review the `ip a` overview on tty1. Open `nmtui` if needed to connect.
   To retry before formatting, run `/etc/setup.sh`.
2. Choose a trusted branch (default master), then ah-w, ah-l or ah-al.
   Press Enter to accept the configured account name, currently `archie`.
3. Check the disk model, size and partitions. Enter accepts a single bracketed
   default for the branch, username or disk. A disk is suggested only when one
   eligible non-removable, non-USB disk is found. Otherwise enter the device
   path or name. Type the full erase confirmation to proceed. Disko may also request confirmation.
4. After installation, enter and repeat the user's password. The account has
   sudo access. No separate root password is set.
5. Run `reboot`, remove the USB, sign in and reconnect to Wi-Fi.

The ISO's setup.sh downloads setuppt2.sh from master as root. That script
clones the selected branch, then runs that revision's setuppt2.sh with its
locked Disko package. Only use a repository and branch you trust. The checkout
is copied to /etc/nixos. Changes to setuppt2.sh, installer/disk.nix and desktop
settings take effect once published, without rebuilding the ISO. An older ISO
that already downloads setuppt2.sh works with this flow.

| GPT partition | Size | Filesystem | Label |
| --- | --- | --- | --- |
| 1 | 2 GiB | FAT32 EFI, /boot | boot |
| 2 | All remaining space | ext4, / | nixos |

NixOS creates a 16 GiB `/swapfile` on the root filesystem. Leave room for it
when sizing the installation. An existing swap partition is left untouched
by a rebuild. Only a fresh installation uses the two-partition layout above.

The layout is unencrypted. Keep the machine physically secure. Hibernation
depends on available swap and hardware support. After installation check
`lsblk -f` and `swapon --show`. If installation fails after formatting,
fix the error and retry nixos-install against the mounted target. Do not
repeat the wipe. Set the account password with `nixos-enter --root /mnt -c 'passwd archie'`.

## Secure Boot

On first boot Lanzaboote generates keys under /var/lib/sbctl if absent and
runs its signing hook. Existing keys are reused. Firmware enrollment is manual.

1. Check `systemctl status generate-sb-keys` and `sudo sbctl status`.
   A skipped service is expected if the keys already exist. Back up the key
   directory securely off the machine. Keep any dual-boot recovery keys handy.
2. Follow the [Lanzaboote firmware guide](https://nix-community.github.io/lanzaboote/getting-started/enable-secure-boot.html)
   for your device. Enter Setup Mode, preserving the revocation database.
   Do not clear all firmware keys.
3. Boot NixOS, run `sudo enroll-secure-boot`, review the status and type
   `ENROLL` to write local and Microsoft keys. If verification fails, stop
   and check the signing service and EFI mount before proceeding.
4. Enable Secure Boot in firmware if necessary, reboot and check `sudo sbctl status`.

## Login checklist

The KDE reminder opens on login. Choose a task by name to run it. Enter
`later` to defer, `done` to stop reminders or `reset` to clear ticks.
Run `archie-setup` at any time. Only initialise Incus on a new installation.
Git commit signing requires your GPG key.

For the optional share, create a root-only credentials file manually.
On an existing host keep your current file.

```sh
sudo mkdir -p /etc/samba
sudo touch /etc/samba/media.creds
sudo chmod 600 /etc/samba/media.creds
sudoedit /etc/samba/media.creds
```

Add separate `username=...` and `password=...` lines. Keep the file out of Git.
Access ~/share to trigger the mount.

## Build an installer

```sh
nix build .#nixosConfigurations.iso.config.system.build.isoImage
```

The ISO is under result/iso. Rebuild it when changing the bootstrap or live environment.
