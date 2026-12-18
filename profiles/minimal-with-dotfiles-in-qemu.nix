{ config, pkgs, ... }:
{
    system.stateVersion = "26.11";
    imports = [
        ../boot/systemd-boot.nix
        ../general/timezone-berlin.nix
        ../nix/flakes.nix
        ../qemu/qemu-guest.nix
        ../filesystems/basic.nix
        ../packages/test.nix
        ../general/sudo-without-password.nix
        ../services/openssh.nix
        ../users/lightjack05.nix
        ../dotfiles/headless.nix
    ];
}
