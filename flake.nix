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
        {
            self,
            nixpkgs,
            home-manager,
            dotfiles,
            ...
        }@inputs:
        {
            nixosConfigurations = {
                minimal-with-dotfiles-in-qemu = nixpkgs.lib.nixosSystem {
                    system = "x86_64-linux";
                    modules = [
                        ./profiles/minimal-in-qemu.nix
                        home-manager.nixosModules.default
                        {
                            nixpkgs.config.allowUnfree = true;
                            home-manager = {
                                useGlobalPkgs = true;
                                useUserPackages = true;
                                extraSpecialArgs = { inherit inputs; };
                                users.LightJack05 = {
                                    imports = [ dotfiles.homeModules.headless ];
                                };
                            };
                        }
                    ];
                };
            };
        };
}
