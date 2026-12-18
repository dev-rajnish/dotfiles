# =============================================================================
#  Home Manager Core Configuration (modules/home/core.nix)
#  Identity, live config symlinks, session variables, and activation hooks
# =============================================================================
{
  config,
  lib,
  pkgs,
  settings,
  ...
}: let
  sys = settings.system;
  apps = settings.apps;
  configDir = "${config.home.homeDirectory}/${sys.dotfilesDir or "_me/nixos-config"}";

  repoConfigDir = ../../config;
  rawConfigEntries = builtins.readDir repoConfigDir;
  validConfigEntries =
    lib.filterAttrs (
      name: _:
        !(lib.hasPrefix "." name)
        && !(lib.hasSuffix "~" name)
        && name != "README.md"
    )
    rawConfigEntries;
  linkedConfigFiles =
    lib.mapAttrs' (name: _: {
      inherit name;
      value.source = config.lib.file.mkOutOfStoreSymlink "${configDir}/config/${name}";
    })
    validConfigEntries;
in {
  home = {
    username = lib.mkDefault sys.username;
    homeDirectory = lib.mkDefault "/home/${sys.username}";
    stateVersion = lib.mkDefault sys.stateVersion;
    backupFileExtension = "backup";
    enableNixpkgsReleaseCheck = true;

    sessionVariables = {
      EDITOR = apps.editor;
      TERMINAL = apps.terminal;
      BROWSER = lib.mkDefault apps.browser;
      SHELL = "${pkgs.fish}/bin/fish";
      MAN_DISABLE_CACHE = 1;
      SSH_ASKPASS = "";
      GIT_ASKPASS = "";
      NIXPKGS_ALLOW_UNFREE = "1";
    };
  };

  programs = {
    home-manager.enable = true;
    nix-index.enable = true;
    man.enable = false;

    obs-studio = {
      enable = true;
      plugins = with pkgs.obs-studio-plugins; [
        wlrobs
        obs-backgroundremoval
        obs-pipewire-audio-capture
        obs-vaapi
        obs-gstreamer
        obs-vkcapture
      ];
    };
  };

  manual.manpages.enable = false;

  xdg.configFile =
    linkedConfigFiles
    // {
      "background".source = config.lib.file.mkOutOfStoreSymlink "${configDir}/assets/wallpaper.jpg";
      "wallpaper.jpg".source = config.lib.file.mkOutOfStoreSymlink "${configDir}/assets/wallpaper.jpg";
    };

  # MIME types are managed by handlr-regex and templates/mimeapps.list
  xdg.mimeApps.enable = false;

  news.display = "silent";

  home.activation = {
    renderTemplates = lib.hm.dag.entryAfter ["writeBoundary"] ''
      if [ -d "${configDir}" ]; then
        $DRY_RUN_CMD echo "Rendering templates..."
        export PATH="${lib.makeBinPath [pkgs.python3 pkgs.minijinja pkgs.coreutils pkgs.findutils pkgs.gnused pkgs.gawk pkgs.which]}:$PATH"
        if [ -x "${configDir}/bin/render-templates" ]; then
          $DRY_RUN_CMD "${configDir}/bin/render-templates" -q || true
        elif [ -f "${configDir}/bin/render-templates" ]; then
          $DRY_RUN_CMD chmod +x "${configDir}/bin/render-templates"
          $DRY_RUN_CMD "${configDir}/bin/render-templates" -q || true
        fi
      fi
    '';

    reloadDesktop = lib.hm.dag.entryAfter ["linkGeneration"] ''
      if [ -n "''${WAYLAND_DISPLAY:-}" ] || [ -n "''${DISPLAY:-}" ]; then
        $DRY_RUN_CMD echo "Reloading desktop daemons..."
        ${pkgs.procps}/bin/pkill -SIGUSR1 kitty 2>/dev/null || true
        if ${pkgs.procps}/bin/pgrep -x wbg >/dev/null 2>&1; then
          ${pkgs.procps}/bin/pkill -x wbg 2>/dev/null || true
          ${pkgs.wbg}/bin/wbg -s "${configDir}/assets/wallpaper.jpg" >/dev/null 2>&1 &
        fi
      fi
    '';
  };
}
