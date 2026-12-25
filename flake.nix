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
        disko = {
            url = "github:nix-community/disko";
            inputs.nixpkgs.follows = "nixpkgs";
        };
        butze = {
            url = "github:LightJack05/butze";
            inputs.nixpkgs.follows = "nixpkgs";
        };
    };

    outputs =
        inputs:
        let
            mkProfile =
                modules:
                inputs.nixpkgs.lib.nixosSystem {
                    system = "x86_64-linux";
                    modules = modules;
                };
            mkDotfilesProfile =
                modules: user: dotfilesProfile:
                inputs.nixpkgs.lib.nixosSystem {
                    system = "x86_64-linux";
                    modules = modules ++ [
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
            # An installer ISO that installs `installedSystem` onto a disk picked
            # from a menu. `installedSystem` must use a disko disk layout
            # (system/filesystems/disko-*.nix).
            mkInstallerIso =
                installedSystem:
                inputs.nixpkgs.lib.nixosSystem {
                    system = "x86_64-linux";
                    specialArgs = {
                        installedSystem = installedSystem;
                    };
                    modules = [
                        ./installer/iso.nix
                    ];
                };

        in
        {
            nixosConfigurations = {
                minimal-with-dotfiles = mkDotfilesProfile [
                    ./profiles/minimal.nix
                    ./hardware/disk-layouts/basic/default.nix
                    ./hardware/configs/qemu-guest.nix
                    ./hardware/configs/generic-pc.nix
                ] "LightJack05" "headless";

                minimal-with-dotfiles-installed = mkDotfilesProfile [
                    ./profiles/minimal.nix
                    ./hardware/disk-layouts/disko/basic-ext4.nix
                    ./hardware/configs/qemu-guest.nix
                    ./hardware/configs/generic-pc.nix
                    inputs.disko.nixosModules.disko
                ] "LightJack05" "headless";

                butze-minimal = mkDotfilesProfile [
                    ./profiles/butze-base.nix
                    inputs.butze.nixosModules.butze
                ] "LightJack05" "butze";

                minimal-with-dotfiles-installer = mkInstallerIso inputs.self.outputs.nixosConfigurations.minimal-with-dotfiles-installed;
            };
        };
}
