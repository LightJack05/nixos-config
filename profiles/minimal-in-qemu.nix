{ config, pkgs, ... }:
{
    system.stateVersion = "27.04";

    imports = [
        ../boot/systemd-boot.nix
        ../general/timezone-berlin.nix
        ../nix/flakes.nix
        ../virtualization/qemu-guest.nix
        ../filesystems/basic.nix
        ../packages/test.nix
        ../general/sudo-without-password.nix
        ../services/openssh.nix
        ../users/lightjack05.nix
    ];
}
