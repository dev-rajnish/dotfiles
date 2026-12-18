# =============================================================================
#  NixOS & Home Manager Configuration (flake.nix)
#  Straightforward flake — no flake-parts, no import-tree magic.
# =============================================================================
{
  description = "NixOS and Home Manager configuration";

  # ---------------------------------------------------------------------------
  # 1. Inputs
  # ---------------------------------------------------------------------------
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    stylix = {
      url = "github:nix-community/stylix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        home-manager.follows = "home-manager";
      };
    };

    firefox-addons = {
      url = "gitlab:rycee/nur-expressions?dir=pkgs/firefox-addons";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Personal NUR-compatible package repository
    xrsh-nixpkgs = {
      url = "path:/home/rsh/_me/xrsh-nixpkgs";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  # ---------------------------------------------------------------------------
  # 2. Outputs
  # ---------------------------------------------------------------------------
  outputs = inputs @ {
    self,
    nixpkgs,
    home-manager,
    stylix,
    nix-index-database,
    treefmt-nix,
    xrsh-nixpkgs,
    ...
  }: let
    # Load TOML settings from settings/*.toml
    readToml = file: let
      path = ./settings + "/${file}";
    in
      if builtins.pathExists path
      then builtins.fromTOML (builtins.readFile path)
      else {};

    # Map theme names in themes/*.toml to pkgs.base16-schemes filenames
    base16Map = {
      "catppuccin-latte" = "catppuccin-latte";
      "catppuccin-mocha" = "catppuccin-mocha";
      "cyberpunk" = "tokyo-night-dark";
      "dracula" = "dracula";
      "everforest-dark" = "everforest-dark-medium";
      "gruvbox-dark" = "gruvbox-dark-medium";
      "gruvbox-light" = "gruvbox-light-medium";
      "kanagawa" = "kanagawa";
      "monokai-pro" = "monokai";
      "nord" = "nord";
      "one-dark" = "onedark";
      "rose-pine" = "rose-pine";
      "rose-pine-dawn" = "rose-pine-dawn";
      "tokyo-night" = "tokyo-night-dark";
      "tokyo-night-day" = "tokyo-night-light";
    };

    theme = readToml "theme.toml";
    selectedTheme = theme.theme or "rose-pine";

    settings = {
      system = readToml "system.toml";
      features = readToml "features.toml";
      apps = readToml "apps.toml";
      ui = readToml "ui.toml";
      inherit theme base16Map;
      base16Scheme = base16Map.${selectedTheme} or "rose-pine";
    };

    system = settings.system.system or "x86_64-linux";
    username = settings.system.username;
    hostname = settings.system.hostname or "nixos";
    defaultGpu = settings.system.gpuDriver or "amd";

    pkgs = import nixpkgs {
      inherit system;
      config.allowUnfree = true;
      overlays = [xrsh-nixpkgs.overlays.default];
    };

    # Helper to build a NixOS host with Home Manager integrated
    mkSystem = {
      hostFile,
      gpuDriver ? defaultGpu,
    }: let
      hostSettings =
        settings
        // {
          system = settings.system // {inherit gpuDriver;};
        };
      specialArgs = {
        inherit inputs self;
        settings = hostSettings;
      };
    in
      nixpkgs.lib.nixosSystem {
        inherit system specialArgs;
        modules = [
          hostFile
          ./modules/nixos
          stylix.nixosModules.stylix
          nix-index-database.nixosModules.default
          home-manager.nixosModules.home-manager
          {
            nixpkgs.overlays = [xrsh-nixpkgs.overlays.default];
            programs.nix-index-database.comma.enable = true;
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              backupFileExtension = "backup";
              extraSpecialArgs = specialArgs;
              sharedModules = [nix-index-database.homeModules.default];
              users.${username} = import ./modules/home;
            };
          }
        ];
      };

    # Helper to build a standalone Home Manager configuration
    mkHome = home-manager.lib.homeManagerConfiguration {
      inherit pkgs;
      extraSpecialArgs = {inherit inputs self settings;};
      modules = [
        ./modules/home
        stylix.homeModules.stylix
        nix-index-database.homeModules.default
        {programs.nix-index-database.comma.enable = true;}
      ];
    };

    defaultHostFile =
      if builtins.pathExists (./modules/hosts + "/${hostname}.nix")
      then ./modules/hosts + "/${hostname}.nix"
      else if defaultGpu == "intel"
      then ./modules/hosts/intel.nix
      else ./modules/hosts/amd.nix;

    defaultHost = mkSystem {
      hostFile = defaultHostFile;
      gpuDriver = defaultGpu;
    };

    treefmtEval = treefmt-nix.lib.evalModule pkgs {
      projectRootFile = "flake.nix";
      settings.global.excludes = [
        "*.png"
        "*.jpg"
        "*.jpeg"
        "*.scm"
        "*.xml"
        "templates/*"
        "templates/**/*"
        "config/*"
        "config/**/*"
      ];
      programs.alejandra.enable = true;
      programs.fish_indent.enable = false;
      programs.shfmt.enable = true;
      programs.taplo.enable = true;
      programs.prettier.enable = true;
      programs.ruff-format.enable = true;
      programs.stylua.enable = true;
    };
  in {
    # NixOS systems (`nixos-rebuild switch --flake .#nixos`)
    nixosConfigurations =
      {
        amd = mkSystem {
          hostFile = ./modules/hosts/amd.nix;
          gpuDriver = "amd";
        };
        intel = mkSystem {
          hostFile = ./modules/hosts/intel.nix;
          gpuDriver = "intel";
        };
      }
      // nixpkgs.lib.genAttrs [hostname "nixos"] (_: defaultHost);

    # Standalone Home Manager (`home-manager switch --flake .#rsh`)
    homeConfigurations = {
      "${username}" = mkHome;
      "${username}@nixos" = mkHome;
      "${username}@amd" = mkHome;
      "${username}@intel" = mkHome;
    };

    # Code formatter (`nix fmt`)
    formatter.${system} = treefmtEval.config.build.wrapper;
  };
}
