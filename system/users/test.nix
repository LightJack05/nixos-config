{ ... }:
{
    users.users.test = {
        isNormalUser = true;
        extraGroups = [
            "wheel"
        ];
        initialPassword = "test";
    };
}
