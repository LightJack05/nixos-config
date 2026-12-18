{ config, pkgs, ... }:
{
    users.users.test = {
        isNormalUser = true;
        extraGroups = [
            "wheel"
        ];
        initialPassword = "test";
    };
}
