{ ... }:
{
  ### Drivers for common disk and USB controllers ###
  # A system installed from the ISO has no hardware-configuration.nix,
  # so load the usual storage drivers to make sure it finds its disk at boot.
  boot.initrd.availableKernelModules = [
    "ahci"
    "nvme"
    "xhci_pci"
    "ehci_pci"
    "usb_storage"
    "usbhid"
    "uas"
    "sd_mod"
    "sr_mod"
    "sdhci_pci"
    "mmc_block"
    "virtio_pci"
    "virtio_blk"
    "virtio_scsi"
  ];
  hardware.enableRedistributableFirmware = true;
}
