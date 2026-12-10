{
  nixConfig = {
    extra-substituters = ["https://noctalia.cachix.org"];
    extra-trusted-public-keys = ["noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="];
  };

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/fbf2e03eba53eead771d8f6eecc70508654cfeaf";
    nixpkgs-stable.url = "github:NixOS/nixpkgs/fbf2e03eba53eead771d8f6eecc70508654cfeaf";
    home-manager = {
      url = "github:nix-community/home-manager/2b13c9cb3aa20653e6f8ee0b7f8331a53ea9b0a9";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    noctalia = {
      url = "github:noctalia-dev/noctalia-shell/57982cbc1adaad1673a8c42f5795e286f9fb5194";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    noctalia-community-plugins = {
      url = "github:noctalia-dev/community-plugins/0f2765b7a1bce370571950b283f4071397ff2e64";
      flake = false;
    };
    catppuccin.url = "github:catppuccin/nix/aa70e775fdb4e998314dd64fb4cf66aeaa87f6dd";
    nix-ld = {
      url = "github:Mic92/nix-ld/6b66b617858e1ae6d435a9592935910c11703fe8";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    llm-agents = {
      url = "github:numtide/llm-agents.nix/60037f203e5f2dd1f318318c93e78a9a5e42646a";
    };
    codex-cli-nix.url = "github:sadjow/codex-cli-nix/516132d5530980bb62b64244c266dcaa2c61a4af";
    niri-float-sticky = {
      url = "github:probeldev/niri-float-sticky/b3e79bd99bf99b993c3348f0051564f9d25f65e4";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = {
    nixpkgs,
    home-manager,
    nix-ld,
    llm-agents,
    ...
  } @ inputs: let
    globals = import ./globals.nix;
    mkSystem = globalsKey: let
      hostGlobals = globals.${globalsKey};
      specialArgs = {
        # these variables will be available to all modules
        inherit inputs;
        globals = hostGlobals;
        hostName = globalsKey;
      };
    in
      nixpkgs.lib.nixosSystem {
        specialArgs = specialArgs;
        modules = [
          {
            nixpkgs.overlays = [
              llm-agents.overlays.shared-nixpkgs
            ];
          }
          ./system
          inputs.catppuccin.nixosModules.catppuccin
          nix-ld.nixosModules.nix-ld
          home-manager.nixosModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = false;
            home-manager.backupFileExtension = "bak";
            home-manager.users.${hostGlobals.username} = {
              imports = [
                ./home
                inputs.noctalia.homeModules.default
                inputs.catppuccin.homeModules.catppuccin
              ];
            };
            home-manager.extraSpecialArgs = specialArgs;
          }
        ];
      };
  in {
    nixosConfigurations = nixpkgs.lib.genAttrs (builtins.attrNames globals) mkSystem;
  };
}
