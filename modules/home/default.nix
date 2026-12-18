# =============================================================================
#  Home Manager Modules Index (modules/home/default.nix)
#  Comment out any line below to disable that module.
# =============================================================================
{
  imports = [
    ./core.nix # User identity, env vars, live ~/.config symlinks, activation hooks
    ./theme.nix # Stylix, fonts, cursor, icons, GTK dconf settings
    ./git.nix # Git configuration
    ./browser.nix # Firefox Developer Edition, Zen Browser, extra browsers
    ./services.nix # User systemd services (cliphist, wayle, polkit agent, keyring)
    ./pkgs.nix # User CLI, GUI, and custom packages
  ];
}
