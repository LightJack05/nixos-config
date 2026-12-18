{ config, pkgs, ... }:
{
    services.openssh = {
        enable = true;
        generateHostKeys = true;
        settings = {
            PasswordAuthentication = false;
            KbdInteractiveAuthentication = false;
            PermitRootLogin = "no";
        };
    };
}
