SHELL=/usr/bin/env bash

# make iso-<profile>      build the installer ISO           -> ./build-iso/iso/*.iso
# make <profile>          build the qcow2 image             -> ./build

iso-%:
	nix build '.#nixosConfigurations.$*-installer.config.system.build.isoImage' --out-link ./build-iso

%:
	bash -c "nix build '.#nixosConfigurations.$@.config.system.build.images.qemu-efi' --out-link ./build"
	
