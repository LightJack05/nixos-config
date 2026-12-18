{ config, pkgs, ... }:

{
  ### Boot ###
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.timeout = 1;


  system.stateVersion = "26.11";

}
