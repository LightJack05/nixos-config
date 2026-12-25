{ ... }:
{
    system.stateVersion = "27.04";

    imports = [
        ../system/time-date/timezone-berlin.nix
        ../system/nix/flakes.nix
        ../system/privilege-escalation/sudo-without-password.nix
        ../system/users/lightjack05-butze.nix
        ../system/shells/zsh.nix
    ];
}
