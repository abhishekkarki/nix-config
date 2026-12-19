#!/usr/bin/env bash
# Runs as root on the NixOS installer ISO, through `make vm/bootstrap0`.
# ERASES the disk, then installs the machine from the repo copy in /root/nix-config.
#
#   install.sh <disk> <machine>     e.g. install.sh /dev/vda vm-utm
set -euo pipefail
disk=$1 name=$2
fail() { echo "$*" >&2; exit 1; }

# Only ever on the live installer, never on an installed system.
[[ -d /iso && -e /etc/NIXOS ]] || fail 'Not the NixOS installer ISO. Refusing to touch disks.'
[[ -b $disk ]] || fail "No disk $disk. Run lsblk and pass NIXDISK=/dev/..."
[[ -f /root/nix-config/flake.nix ]] || fail 'Repo copy missing in /root/nix-config.'

echo "Partitioning $disk"
parted -s "$disk" -- mklabel gpt
parted -s "$disk" -- mkpart ESP fat32 1MB 1GB
parted -s "$disk" -- set 1 esp on
parted -s "$disk" -- mkpart swap linux-swap 1GB 5GB
parted -s "$disk" -- mkpart nixos ext4 5GB 100%
udevadm settle

mkfs.fat -F 32 -n boot /dev/disk/by-partlabel/ESP
mkswap -L swap /dev/disk/by-partlabel/swap
mkfs.ext4 -F -L nixos /dev/disk/by-partlabel/nixos

mount /dev/disk/by-partlabel/nixos /mnt
mkdir -p /mnt/boot
mount -o umask=077 /dev/disk/by-partlabel/ESP /mnt/boot
swapon /dev/disk/by-partlabel/swap

echo "Installing $name"
export NIX_CONFIG='experimental-features = nix-command flakes'
nixos-install --flake "/root/nix-config#$name" --no-root-passwd --no-channel-copy

echo 'Installed. Rebooting; remove the ISO from the VM afterwards.'
reboot
