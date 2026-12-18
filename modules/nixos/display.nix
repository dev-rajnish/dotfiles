# =============================================================================
#  Display Manager & Optional Desktop Environments (modules/nixos/display.nix)
#  Driven by settings/features.toml
# =============================================================================
{
  config,
  lib,
  pkgs,
  settings,
  ...
}: let
  features = settings.features;
  dm = features.displayManager or "tuigreet";
  isTuigreet = dm == "tuigreet";
  isLy = dm == "ly";
  isGdm = dm == "gdm";

  de = features.desktopEnvironment or "none";
  enableBudgie = de == "budgie" || (features.enableBudgie or false);
  enableXfce = de == "xfce" || (features.enableXfce or false);

  enableAutoLogin = features.enableAutoLogin or false;
  username = settings.system.username;

  niriQuiet = pkgs.writeShellScript "niri-session-quiet" ''
    exec ${pkgs.niri}/bin/niri-session >/dev/null 2>&1
  '';

  tuigreetArgs = lib.cli.toCommandLineShellGNU {} {
    sessions = "${config.services.displayManager.sessionData.desktops}/share/wayland-sessions:${config.services.displayManager.sessionData.desktops}/share/xsessions";
    cmd = "${niriQuiet}";
    time = true;
    time-format = "%I:%M %p | %A, %d %B %Y";
    user-menu = true;
    user-menu-min-uid = 1000;
    user-menu-max-uid = 60000;
    remember = true;
    remember-session = true;
    asterisks = true;
    greeting = "Welcome back to NixOS";
    width = 70;
    window-padding = 2;
    container-padding = 2;
    prompt-padding = 1;
    power-shutdown = "systemctl poweroff";
    power-reboot = "systemctl reboot";
  };
in {
  services.seatd.enable = isTuigreet;

  services.greetd = lib.mkIf isTuigreet {
    enable = true;
    settings = {
      terminal.vt = 1;
      initial_session = lib.mkIf enableAutoLogin {
        command = "${niriQuiet}";
        user = username;
      };
      default_session = {
        command = "${lib.getExe pkgs.tuigreet} ${tuigreetArgs}";
        user = "greeter";
      };
    };
  };

  systemd.services.greetd.serviceConfig = lib.mkIf isTuigreet {
    Type = "idle";
    StandardInput = "tty";
    StandardOutput = "tty";
    StandardError = "journal";
    TTYReset = true;
    TTYVHangup = true;
    TTYVTDisallocate = true;
  };

  services.displayManager = lib.mkIf (isLy || isGdm) {
    ly = lib.mkIf isLy {
      enable = true;
      settings = {
        bg = 0;
        fg = 7;
        active_fg = 5;
        border_fg = 5;
        bigclock = true;
        blank_box = true;
        hide_borders = false;
        margin_box_h = 2;
        margin_box_v = 1;
        hide_password = false;
        clear_password = false;
        animation = "none";
      };
    };
    gdm = lib.mkIf isGdm {
      enable = true;
      autoSuspend = false;
      settings.debug.enable = false;
    };
    defaultSession = "niri";
  };

  services.desktopManager.budgie = lib.mkIf enableBudgie {
    enable = true;
    extraPlugins = with pkgs; [budgie-analogue-clock-applet];
  };

  services.xserver = lib.mkIf enableXfce {
    enable = true;
    desktopManager.xfce.enable = true;
  };
}
