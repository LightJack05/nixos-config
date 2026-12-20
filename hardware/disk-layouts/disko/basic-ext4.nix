{ ... }:
{
  ### Disk layout for the installer ISO: GPT, EFI partition, ext4 root, no encryption ###
  # disko formats the disk from this at install time, and generates
  # fileSystems for the installed system.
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
          root = {
            size = "100%";
            content = {
              type = "filesystem";
              format = "ext4";
              mountpoint = "/";
            };
          };
        };
      };
    };
  };
}
