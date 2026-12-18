# =============================================================================
#  Kanata Keyboard Remapping Daemon (modules/nixos/kanata.nix)
# =============================================================================
{
  lib,
  pkgs,
  settings,
  ...
}: let
  username = settings.system.username;
in
  lib.mkIf (settings.features.enableKanata or false) {
    environment.systemPackages = [pkgs.kanata];

    hardware.uinput.enable = true;
    services.udev.extraRules = ''KERNEL=="uinput", OWNER="${username}", MODE="0600"'';
    users.users.${username}.extraGroups = ["input" "uinput"];

    services.kanata = {
      enable = true;
      package = pkgs.kanata;
      keyboards."default" = {
        devices = [];
        extraArgs = ["--nodelay"];
        extraDefCfg = ''
          process-unmapped-keys yes
          concurrent-tap-hold yes
        '';
        config = builtins.readFile ./kanata.config.kbd;
      };
    };
  }
