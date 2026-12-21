{
  description = "NixOS configuration with nixos-unstable channel with specific commit hash";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/9755fc6210088c24e6a0d95d484776c6dcad4e3d";
    
    # only for vscode
    nixpkgs-vscode.url="github:NixOS/nixpkgs/master";

    # newer nixpkgs, only for packages missing in the main pin (e.g. winboat)
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/3ed67ec0a4d3c7ab4ae1f04f8ee8df07bfa506a2";

    # wordcraft is built from source and takes ~18 minutes, with no binary cache
    # to fall back on. It gets its own pin so that bumping nixpkgs-unstable for
    # some other package does not change its rustc and force a full recompile.
    # Currently the same revision as nixpkgs-unstable, so both share a store.
    nixpkgs-wordcraft.url = "github:NixOS/nixpkgs/3ed67ec0a4d3c7ab4ae1f04f8ee8df07bfa506a2";

    # nix home manager
    home-manager = {
      url = "github:nix-community/home-manager/35b98d20ca8f4ca1f6a2c30b8a2c8bb305a36d84";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # simple completion language server, used for helix
    scls = {
      inputs.nixpkgs.follows = "nixpkgs";
      url = "github:estin/simple-completion-language-server";
    };

    # iwd menu with rofi
    iwmenu = {
      inputs.nixpkgs.follows = "nixpkgs";
      url = "github:e-tho/iwmenu";
    };

    # serena, the coding-agent MCP server. Pinned to the revision that was
    # installed with `nix profile`. It does not follow our nixpkgs on purpose, so
    # it builds with the nixpkgs from its own lock, exactly as that install did.
    serena = {
      url = "github:oraios/serena/15c49a362957deeb31adacabe482ec1e32b1667c";
    };

    # nix flake utils to build each system
    flake-utils = {
      url = "github:numtide/flake-utils";
    };
  };

  outputs =
    { self, ... }@inputs:
    inputs.flake-utils.lib.eachDefaultSystemPassThrough (system: {
      inherit self;
      nixosConfigurations = {
        developer = inputs.nixpkgs.lib.nixosSystem {
          inherit system;
          modules = [
            ./hardware-configuration.nix
            ./configuration.nix
            inputs.home-manager.nixosModules.home-manager
          ];
          specialArgs = { inherit inputs; };
        };
      };

      homeConfigurations = {
        i = inputs.home-manager.lib.homeManagerConfiguration {
          pkgs = import inputs.nixpkgs {
            inherit system;
            config.allowUnfree = true;
          };
          modules = [
            ./home-manager/home.nix
            {
              home = rec {
                username = "kim";
                homeDirectory = "/home/${username}";
                stateVersion = "25.05";
              };
            }
          ];
          extraSpecialArgs = { inherit inputs; };
        };
      };
    });
}
