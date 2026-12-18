{ config, pkgs, ... }:
{
  security.sudo.wheelNeedsPassword = false;

  users.users.LightJack05 = {
    isNormalUser = true;
    extraGroups = [
      "wheel"
    ];
    initialPassword = "changeme";
  };
}
