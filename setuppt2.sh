#!/usr/bin/env bash
set -euo pipefail
fail() { echo "$*" >&2; exit 1; }
[[ $EUID == 0 ]] || exec sudo bash "$0" "$@"
[[ -d /sys/firmware/efi && -e /iso ]] || fail "Boot the NixOS installer in UEFI mode."
export NIX_CONFIG="experimental-features = nix-command flakes"
if [[ ${1:-} != --checkout ]]; then
  read -rp "Git branch [master]: " branch
  work=$(mktemp -d)
  trap 'rm -rf -- "$work"' EXIT
  git clone --depth 1 --branch "${branch:-master}" \
    https://github.com/iLikeToCode/nixos-config "$work/config"
  cd "$work/config"
  git log -1 --oneline
  # Even older ISOs only need Git and Nix. Use this revision's installer and tools.
  nix shell .#disko -c bash ./setuppt2.sh --checkout
  exit
fi
read -rp "Machine (ah-w, ah-l, ah-al): " host
case "$host" in ah-w|ah-l|ah-al) ;; *) fail "Unknown machine." ;; esac
flake=".#nixosConfigurations.$host.config"
account=$(nix eval --raw "$flake.users.users" --apply '
  users: let names = builtins.filter (n: users.${n}.isNormalUser) (builtins.attrNames users);
  in assert builtins.length names == 1; builtins.head names')
read -rp "Confirm the configured username ($account): " name
[[ $name == "$account" ]] || fail "Username does not match this configuration."
echo "Checking system before making changes..."
nix build --dry-run --no-link "$flake.system.build.toplevel"
lsblk -o PATH,TYPE,SIZE,MODEL,FSTYPE,LABEL,MOUNTPOINTS
read -rp "Whole disk to ERASE (e.g. /dev/nvme0n1): " disk
[[ $disk =~ ^/dev/(sd[a-z]+|vd[a-z]+|nvme[0-9]+n[0-9]+|mmcblk[0-9]+)$ && -b $disk ]] ||
  fail "Expected a whole disk."
check_disk() {
  [[ $(lsblk -dnro TYPE "$disk") == disk && $(lsblk -dnro RO "$disk") == 0 ]] ||
    fail "Not a writable disk."
  local mounts types
  mounts=$(lsblk -nrpo MOUNTPOINTS "$disk")
  types=$(lsblk -nro TYPE "$disk")
  [[ ! $mounts =~ [^[:space:]] && $types =~ ^disk([[:space:]]part)*$ ]] ||
    fail "Disk is mounted or in use."
  ! mountpoint -q /mnt || fail "/mnt is already mounted."
  local path label
  while read -r path label; do
    if [[ $label == boot || $label == nixos ]]; then
      [[ $(lsblk -dnro PKNAME "$path") == "${disk##*/}" ]] ||
        fail "Another disk has label $label. Disconnect it first."
    fi
  done < <(lsblk -nrpo PATH,LABEL)
}
check_disk
disko --dry-run --mode destroy,format,mount --argstr device "$disk" ./installer/disk.nix
read -rp "All partitions and data will be lost. Type ERASE $disk to continue: " confirm
[[ $confirm == "ERASE $disk" ]] || fail "Cancelled."
check_disk
disko --mode destroy,format,mount --argstr device "$disk" ./installer/disk.nix
mountpoint -q /mnt && mountpoint -q /mnt/boot || fail "Missing target mounts."
mkdir -p /mnt/etc/nixos
cp -a ./. /mnt/etc/nixos/
nixos-install --flake "/mnt/etc/nixos#$host" --no-root-password
echo "Set the password for $account (also used for sudo)."
until nixos-enter --root /mnt -c "passwd $account"; do echo "Password setup failed. Retry."; done
echo "Installation complete. Run reboot and remove the installer USB."
