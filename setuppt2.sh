#!/usr/bin/env bash
set -euo pipefail
fail() { echo "$*" >&2; exit 1; }
read_default() {
  local answer
  read -rp "$2 [$3]: " answer || exit 1
  printf -v "$1" '%s' "${answer:-$3}"
}
[[ $EUID == 0 ]] || exec sudo bash "$0" "$@"
[[ -d /sys/firmware/efi && -e /iso ]] || fail "Boot the NixOS installer in UEFI mode."
export NIX_CONFIG="experimental-features = nix-command flakes"
if [[ ${1:-} != --checkout ]]; then
  read_default branch "Git branch" master
  work=$(mktemp -d)
  trap 'rm -rf -- "$work"' EXIT
  git clone --depth 1 --branch "$branch" \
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
while true; do
  read_default name Username "$account"
  [[ $name == "$account" ]] && break
  echo "This configuration uses $account. Press Enter to accept it." >&2
done
echo "Checking system before making changes..."
nix build --dry-run --no-link "$flake.system.build.toplevel"
lsblk -o PATH,TYPE,SIZE,MODEL,FSTYPE,LABEL,MOUNTPOINTS
check_disk() (
  local disk=$1
  [[ $disk =~ ^/dev/(sd[a-z]+|vd[a-z]+|nvme[0-9]+n[0-9]+|mmcblk[0-9]+)$ && -b $disk ]] ||
    fail "Expected a whole disk."
  [[ $(lsblk -dnro TYPE "$disk") == disk && $(lsblk -dnro RO "$disk") == 0 ]] ||
    fail "Not a writable disk."
  local mounts types
  mounts=$(lsblk -nrpo MOUNTPOINTS "$disk") || exit 1
  types=$(lsblk -nro TYPE "$disk") || exit 1
  [[ ! $mounts =~ [^[:space:]] && $types =~ ^disk([[:space:]]part)*$ ]] ||
    fail "Disk is mounted or in use."
  ! mountpoint -q /mnt || fail "/mnt is already mounted."
  local path label labels
  labels=$(lsblk -nrpo PATH,LABEL) || exit 1
  while read -r path label; do
    if [[ $label == boot || $label == nixos ]]; then
      [[ $(lsblk -dnro PKNAME "$path") == "${disk##*/}" ]] ||
        fail "Another disk has label $label. Disconnect it first."
    fi
  done <<< "$labels"
)

# Only suggest a single unused, non-removable, non-USB disk.
candidates=()
devices=$(lsblk -bdnrpo PATH,SIZE,RM,TRAN)
while read -r path bytes removable transport; do
  [[ $bytes -gt 0 && $removable == 0 && $transport != usb ]] || continue
  if check_disk "$path" 2>/dev/null; then
    candidates+=("$path")
  fi
done <<< "$devices"
while true; do
  if (( ${#candidates[@]} == 1 )); then
    read_default disk "Whole disk to ERASE" "${candidates[0]}"
  else
    read -rp "Whole disk to ERASE (enter device path): " disk
  fi
  [[ $disk == /dev/* ]] || disk="/dev/$disk"
  check_disk "$disk" && break
done
disko --dry-run --mode destroy,format,mount --argstr device "$disk" ./installer/disk.nix
read -rp "All partitions and data will be lost. Type ERASE $disk to continue: " confirm
[[ $confirm == "ERASE $disk" ]] || fail "Cancelled."
check_disk "$disk"
disko --mode destroy,format,mount --argstr device "$disk" ./installer/disk.nix
mountpoint -q /mnt && mountpoint -q /mnt/boot || fail "Missing target mounts."
mkdir -p /mnt/etc/nixos
cp -a ./. /mnt/etc/nixos/
nixos-install --flake "/mnt/etc/nixos#$host" --no-root-password
echo "Set the password for $account (also used for sudo)."
until nixos-enter --root /mnt -c "passwd $account"; do echo "Password setup failed. Retry."; done
echo "Installation complete. Run reboot and remove the installer USB."
