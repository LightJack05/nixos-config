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
        inputs:
        let
            mkProfile =
                profile:
                inputs.nixpkgs.lib.nixosSystem {
                    system = "x86_64-linux";
                    modules = [
                        profile
                    ];
                };
            mkDotfilesProfile =
                profile: user: dotfilesProfile:
                inputs.nixpkgs.lib.nixosSystem {
                    system = "x86_64-linux";
                    modules = [
                        profile
                        inputs.home-manager.nixosModules.default
                        {
                            nixpkgs.config.allowUnfree = true;
                            home-manager = {
                                useGlobalPkgs = true;
                                useUserPackages = true;
                                extraSpecialArgs = { inherit inputs; };
                                users."${user}" = {
                                    imports = [ inputs.dotfiles.homeModules."${dotfilesProfile}" ];
                                };
                            };
                        }
                    ];

                };
        in
        {
            nixosConfigurations = {
                minimal-with-dotfiles-in-qemu =
                    mkDotfilesProfile ./profiles/minimal-in-qemu.nix "LightJack05"
                        "headless";
            };
        };
}
