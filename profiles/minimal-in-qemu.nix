{ ... }:
{
    system.stateVersion = "27.04";

    imports = [
        ../system/boot/systemd-boot.nix
        ../system/time-date/timezone-berlin.nix
        ../system/nix/flakes.nix
        ../system/virtualization/qemu-guest.nix
        ../system/filesystems/basic.nix
        ../system/packages/test.nix
        ../system/privilege-escalation/sudo-without-password.nix
        ../services/ssh/openssh.nix
        ../system/users/lightjack05.nix
    ];
}
