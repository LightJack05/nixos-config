{
    inputs = {
        nixpkgs = {
            url = "github:NixOS/nixpkgs/nixos-unstable";
        };
        home-manager = {
            url = "github:nix-community/home-manager/master";
            inputs.nixpkgs.follows = "nixpkgs";
        };
        dotfiles = {
            url = "github:LightJack05/dotfiles/main";
            inputs.nixpkgs.follows = "nixpkgs";
        };
    };

    outputs =
        { self, nixpkgs, ... }@inputs:
        {
            nixosConfigurations = {
                minimal-with-dotfiles-in-qemu = nixpkgs.lib.nixosSystem {
                    specialArgs = { inherit inputs; };
                    modules = [ ./configs/minimal-with-dotfiles-in-qemu.nix ];
                };
            };
        };
}
