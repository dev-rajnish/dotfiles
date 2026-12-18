# =============================================================================
#  Home Manager Theme, Fonts, Cursor & Icons (modules/home/theme.nix)
# =============================================================================
{
  lib,
  pkgs,
  settings,
  ...
}: let
  ui = settings.ui;
  fonts = ui.fonts or {};
  sizes = ui.sizes or {};
  cursor = ui.cursor or {};
  icons = ui.icons or {};
  polarity = settings.theme.polarity or "dark";
  desktopFontSize = "${toString (builtins.floor (sizes.desktop or 12.0))}pt";
  schemeFile = "${pkgs.base16-schemes}/share/themes/${settings.base16Scheme}.yaml";
in {
  stylix = {
    enable = true;
    enableReleaseChecks = false;
    autoEnable = false;
    inherit polarity;
    base16Scheme = schemeFile;

    targets = {
      gtk.enable = true;
      gnome.enable = false;
    };

    cursor = {
      package = pkgs.bibata-cursors;
      name = cursor.name or "Bibata-Modern-Classic";
      size = cursor.size or 32;
    };

    icons = {
      enable = true;
      package = pkgs.tela-circle-icon-theme;
      dark = icons.dark or icons.theme or "Tela-circle-dark";
      light = icons.light or icons.theme or "Tela-circle-light";
    };

    fonts = {
      sizes.applications = builtins.floor (sizes.desktop or 12.0);
      emoji = {
        name = fonts.emoji or "Noto Color Emoji";
        package = pkgs.noto-fonts-color-emoji;
      };
      monospace = {
        name = fonts.mono or "JetBrainsMono Nerd Font";
        package = pkgs.nerd-fonts.jetbrains-mono;
      };
      sansSerif = {
        name = fonts.sans or "Inter";
        package = pkgs.inter;
      };
      serif = {
        name = fonts.serif or "Inter";
        package = pkgs.inter;
      };
    };
  };

  fonts.fontconfig.enable = true;

  dconf.settings = {
    "org/gnome/desktop/interface" = {
      color-scheme = lib.mkDefault (
        if polarity == "dark"
        then "prefer-dark"
        else "default"
      );
      cursor-theme = lib.mkDefault (cursor.name or "Bibata-Modern-Classic");
      cursor-size = lib.mkDefault (cursor.size or 32);
      icon-theme = lib.mkDefault (
        if polarity == "dark"
        then (icons.dark or icons.theme or "Tela-circle-dark")
        else (icons.light or icons.theme or "Tela-circle-light")
      );
      font-name = lib.mkDefault "${fonts.sans or "Inter"} ${desktopFontSize}";
      document-font-name = lib.mkDefault "${fonts.sans or "Inter"} ${desktopFontSize}";
      monospace-font-name = lib.mkDefault "${fonts.mono or "JetBrainsMono Nerd Font"} ${desktopFontSize}";
    };
  };
}
