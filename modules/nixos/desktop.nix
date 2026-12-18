# =============================================================================
#  Desktop Services, Polkit, Keyring & Portals (modules/nixos/desktop.nix)
# =============================================================================
{
  lib,
  pkgs,
  settings,
  ...
}: let
  dm = settings.features.displayManager or "tuigreet";
in {
  environment.systemPackages = with pkgs; [
    xdg-utils
    polkit_gnome
    gnome-keyring
    gcr_4
  ];

  programs = {
    dconf.enable = true;
    niri.enable = true;
    thunar = {
      enable = true;
      plugins = with pkgs; [
        thunar-archive-plugin
        thunar-volman
        thunar-media-tags-plugin
      ];
    };
    direnv = {
      enable = true;
      nix-direnv.enable = true;
    };
  };

  services.flatpak.enable = true;
  services.gvfs.enable = true;
  services.envfs.enable = true;
  services.tumbler.enable = true;

  security.polkit = {
    enable = true;
    extraConfig = ''
      polkit.addRule(function(action, subject) {
        if (subject.isInGroup("wheel")) {
          if (action.id.indexOf("org.freedesktop.secrets") === 0 ||
              action.id.indexOf("org.freedesktop.secret") === 0 ||
              action.id.indexOf("org.gnome.keyring") === 0) {
            return polkit.Result.YES;
          }
          if (action.id == "org.freedesktop.udisks2.filesystem-mount" ||
              action.id == "org.freedesktop.udisks2.filesystem-mount-system" ||
              action.id == "org.freedesktop.udisks2.encrypted-unlock" ||
              action.id == "org.freedesktop.udisks2.eject-media") {
            return polkit.Result.YES;
          }
        }
      });
    '';
  };

  services.gnome.gnome-keyring.enable = true;

  security.pam.services = lib.mkMerge [
    {
      login.enableGnomeKeyring = true;
      niri.enableGnomeKeyring = true;
      swaylock = {};
    }
    (lib.mkIf (dm == "tuigreet") {
      greetd.enableGnomeKeyring = true;
    })
    (lib.mkIf (dm == "ly") {
      ly.enableGnomeKeyring = true;
    })
    (lib.mkIf (dm == "gdm") {
      gdm.enableGnomeKeyring = true;
      gdm-autologin.enableGnomeKeyring = true;
    })
  ];

  xdg.portal = {
    enable = true;
    wlr.enable = false;
    extraPortals = with pkgs; [
      xdg-desktop-portal-gnome
      xdg-desktop-portal-gtk
    ];
    config = {
      common.default = lib.mkDefault ["gtk"];
      niri = {
        default = lib.mkForce ["gnome" "gtk"];
        "org.freedesktop.impl.portal.ScreenCast" = "gnome";
        "org.freedesktop.impl.portal.Screenshot" = "gnome";
        "org.freedesktop.impl.portal.FileChooser" = "gtk";
        "org.freedesktop.impl.portal.OpenURI" = "gtk";
        "org.freedesktop.impl.portal.AppChooser" = "gtk";
        "org.freedesktop.impl.portal.Settings" = "gtk";
      };
    };
  };
}
