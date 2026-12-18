# =============================================================================
#  User Packages (modules/home/pkgs.nix)
#  Custom apps (`helium`, `plain-app`) come from the `xrsh-nixpkgs` overlay.
# =============================================================================
{
  pkgs,
  lib,
  settings,
  ...
}: let
  features = settings.features;

  # Helper scripts from ./bin installed onto PATH
  configScripts = pkgs.runCommandLocal "config-scripts" {} ''
    mkdir -p $out/bin
    cp -a ${../../bin}/* $out/bin/
    chmod +x $out/bin/*
  '';

  # Toggle any group with `enable = true / false`
  packageGroups = {
    custom = {
      enable = true;
      packages = with pkgs; [
        configScripts
        dconf
        helium # from xrsh-nixpkgs
        plain-app # from xrsh-nixpkgs
      ];
    };

    editorAndShell = {
      enable = true;
      packages = with pkgs; [
        fish
        neovim
        yazi
        fd
        fzf
        tree-sitter
      ];
    };

    fileAndCliTools = {
      enable = true;
      packages = with pkgs; [
        bat
        choose
        entr
        eza
        file
        libsecret
        minijinja
        ripgrep
        rsync
        sd
        stow
        tldr
      ];
    };

    archives = {
      enable = true;
      packages = with pkgs; [
        ouch
        p7zip
        unrar
        zip
      ];
    };

    monitoring = {
      enable = features.enableMonitoring or true;
      packages = with pkgs; [
        alsa-utils
        btop
        duf
        dust
        fastfetch
        fatrace
        gdu
        htop
        iotop
        lm_sensors
        ncdu
        nvme-cli
        pciutils
        powertop
        radeontop
        smartmontools
        sysstat
      ];
    };

    visuals = {
      enable = features.enableVisuals or true;
      packages = with pkgs; [
        cava
        cbonsai
        cmatrix
        glow
        zellij
      ];
    };

    mediaAndDocs = {
      enable = true;
      packages = with pkgs; [
        gpu-screen-recorder
        imv
        mpv
        pwvucontrol
        readest
        zathura
      ];
    };

    hardware = {
      enable = true;
      packages = with pkgs; [
        android-tools
      ];
    };

    guiEditors = {
      enable = true;
      packages = with pkgs; [
        vscodium-fhs
        antigravity-ide-fhs
        zed-editor-fhs
      ];
    };

    desktopUtils = {
      enable = true;
      packages = with pkgs; [
        kitty
        handlr-regex
        nwg-displays
        file-roller
        seahorse
        (nemo-with-extensions.override {
          extensions = [
            nemo-fileroller
            nemo-emblems
            nemo-python
          ];
        })
      ];
    };

    windowManager = {
      enable = true;
      packages = with pkgs; [
        nirius
        wlr-randr
        fuzzel
        rofi
        mpvpaper
        wbg
        waypaper
        brightnessctl
        pamixer
        playerctl
        swayidle
        swaylock-effects
        wlogout
        libnotify
        wayle
        cliphist
        grim
        nwg-clipman
        slurp
        wev
        wl-clipboard
      ];
    };

    programmingLanguages = {
      enable = features.enableProgrammingLang or true;
      packages = with pkgs; [
        python3
        python3Packages.pip
        python3Packages.virtualenv
        uv
        nodejs_22
        bun
        deno
        go
        rustup
        musl
        clang
        mold
        zig
        luajit
        alejandra
        shfmt
        shellcheck
        stylua
        ruff
        prettier
        clang-tools
      ];
    };

    devTools = {
      enable = features.enableDevPkg or true;
      packages = with pkgs; [
        gh
        delta
        difftastic
        lazygit
        exercism
        rustlings
        httpie
        cloudflared
        wrangler
        cmake
        ninja
        gnumake
        pkg-config
        sqlite
        jq
        jnv
      ];
    };

    fhsEnv = {
      enable = true;
      packages = [
        (pkgs.buildFHSEnv {
          name = "fhs-env";
          targetPkgs = pkgs:
            with pkgs; [
              cmake
              gcc
              glibc.dev
              gnumake
              libxml2.dev
              openssl.dev
              pkg-config
              zlib.dev
            ];
          runScript = pkgs.writeScript "fhs-entry" ''
            if [ $# -eq 0 ]; then
              exec "''${SHELL:-bash}"
            else
              exec "$@"
            fi
          '';
        })
      ];
    };
  };
in {
  home.packages = lib.concatMap (
    group:
      if group.enable
      then group.packages
      else []
  ) (builtins.attrValues packageGroups);

  home.sessionPath = ["$HOME/.local/bin"];
}
