{ ... }:
{
  security.sudo.wheelNeedsPassword = false;

  users.users.LightJack05 = {
    isNormalUser = true;
    extraGroups = [
      "wheel"
    ];
    openssh.authorizedKeys.keys = [
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJfCoF/uQHXC0wOZqZ6X8y/XmM2xN1C5Ah1QQHNFUmju LightJack05@Banana-Book"
    ];
  };
}
