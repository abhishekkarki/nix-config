# Disk and boot layout for the UTM VM, matching what `make vm/bootstrap0`
# creates. Partitions are found by GPT name, so the disk device (vda, nvme0n1)
# does not matter.
{ lib, ... }:

{
  boot.initrd.availableKernelModules = [
    "virtio_pci" "virtio_blk" "virtio_scsi" "virtio_net" "virtio_console"
    "xhci_pci" "usbhid" "usb_storage" "sr_mod" "nvme"
  ];

  boot.loader.systemd-boot.enable = true;
  # Install to the fallback EFI path only, which every UEFI firmware boots.
  boot.loader.efi.canTouchEfiVariables = false;

  fileSystems."/" = {
    device = "/dev/disk/by-partlabel/nixos";
    fsType = "ext4";
  };

  fileSystems."/boot" = {
    device = "/dev/disk/by-partlabel/ESP";
    fsType = "vfat";
    options = [ "fmask=0077" "dmask=0077" ];
  };

  swapDevices = [ { device = "/dev/disk/by-partlabel/swap"; } ];

  nixpkgs.hostPlatform = lib.mkDefault "aarch64-linux";
}
