SHELL=/usr/bin/env bash

%:
	bash -c "nix build '.#nixosConfigurations.$@.config.system.build.images.qemu-efi' --out-link ./build"
	
