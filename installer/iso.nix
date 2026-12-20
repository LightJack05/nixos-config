{ config, lib, pkgs, modulesPath, installedSystem, ... }:
let
  # The menu-driven installer (installer.sh), packaged as the `nixos-installer` command.
  installer = pkgs.writeShellApplication {
    name = "nixos-installer";
    runtimeInputs = [
      pkgs.dialog
      config.system.build.nixos-install
    ];
    # No "errexit": dialog returns non-zero when you press Back or Cancel.
    bashOptions = [ "nounset" "pipefail" ];
    text = builtins.readFile ./installer.sh;
  };
in
{
  ### The live system on the installer ISO ###
  # Based on the official minimal NixOS ISO.
  imports = [ "${modulesPath}/installer/cd-dvd/installation-cd-minimal.nix" ];

  # What to install. Writing the store paths into /etc also puts the whole
  # installed system onto the ISO, so installing needs no network.
  environment.etc."installer/system".text = "${installedSystem.config.system.build.toplevel}";
  environment.etc."installer/disko-script".text = "${installedSystem.config.system.build.diskoScript}";
  environment.etc."installer/dialogrc".source = ./dialogrc;

  environment.systemPackages = [ installer ];

  # Log in as root on tty1 and start the installer there. The other ttys
  # (Alt+F2, ...) give a normal shell.
  services.getty.autologinUser = lib.mkForce "root";
  programs.bash.loginShellInit = ''
    if [ "$(tty)" = /dev/tty1 ]; then
      nixos-installer
    fi
  '';

  image.baseName = lib.mkForce "nixos-installer";
  isoImage.appendToMenuLabel = " installer";

  # Keep the ISO small
  documentation.enable = lib.mkForce false;
  documentation.man.enable = lib.mkForce false;
  documentation.doc.enable = lib.mkForce false;
  documentation.nixos.enable = lib.mkForce false;
  boot.loader.grub.memtest86.enable = lib.mkForce false;
  boot.supportedFilesystems.zfs = lib.mkForce false;
}
