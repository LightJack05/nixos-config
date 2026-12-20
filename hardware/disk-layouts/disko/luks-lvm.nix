{ ... }:
{
  ### Disk layout for the installer ISO: GPT, EFI partition, LUKS2 -> LVM (swap + root) ###
  # disko formats the disk from this at install time, and generates
  # fileSystems, swapDevices and the LUKS unlock config for the installed system.
  # Needs the disko module (inputs.disko.nixosModules.disko).
  disko.devices = {
    disk.main = {
      type = "disk";
      # The installer links this path to the disk you pick in its menu.
      device = "/run/installer-target";
      content = {
        type = "gpt";
        partitions = {
          ESP = {
            size = "1G";
            type = "EF00";
            content = {
              type = "filesystem";
              format = "vfat";
              mountpoint = "/boot";
              mountOptions = [ "umask=0077" ];
            };
          };
          luks = {
            size = "100%";
            content = {
              type = "luks";
              name = "cryptroot";
              # The installer writes the passphrase you type here. It is only
              # used while formatting; at boot you are asked for it.
              passwordFile = "/tmp/disk-passphrase";
              extraFormatArgs = [ "--type" "luks2" ];
              settings.allowDiscards = true;
              content = {
                type = "lvm_pv";
                vg = "vg0";
              };
            };
          };
        };
      };
    };

    lvm_vg.vg0 = {
      type = "lvm_vg";
      lvs = {
        swap = {
          size = "4G";
          content = {
            type = "swap";
          };
        };
        root = {
          size = "100%FREE";
          content = {
            type = "filesystem";
            format = "ext4";
            mountpoint = "/";
          };
        };
      };
    };
  };
}
