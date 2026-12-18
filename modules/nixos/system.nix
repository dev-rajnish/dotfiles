# =============================================================================
#  Base System Configuration (modules/nixos/system.nix)
#  Users, locale, keyboard layout, Nix daemon settings, and system utilities
# =============================================================================
{
  pkgs,
  settings,
  ...
}: let
  sys = settings.system;
  username = sys.username;
  locale = sys.defaultLocale or "en_US.UTF-8";
  regionLocale = sys.regionLocale or locale;
in {
  users.groups.adbusers = {};
  users.users = {
    ${username} = {
      isNormalUser = true;
      initialPassword = username;
      shell = pkgs.fish;
      ignoreShellProgramCheck = true;
      description = username;
      extraGroups = [
        "networkmanager"
        "wheel"
        "video"
        "render"
        "input"
        "podman"
        "seat"
        "adbusers"
        "kvm"
        "libvirtd"
        "audio"
      ];
    };
    root.initialPassword = "nixos";
  };

  time.timeZone = sys.timeZone;
  environment.variables = {
    LANG = locale;
    LC_ALL = locale;
    NIXPKGS_ALLOW_UNFREE = "1";
    MAN_DISABLE_CACHE = 1;
  };
  i18n = {
    defaultLocale = locale;
    extraLocaleSettings = {
      LC_ADDRESS = regionLocale;
      LC_IDENTIFICATION = regionLocale;
      LC_MEASUREMENT = regionLocale;
      LC_MONETARY = regionLocale;
      LC_NAME = regionLocale;
      LC_NUMERIC = regionLocale;
      LC_PAPER = regionLocale;
      LC_TELEPHONE = regionLocale;
      LC_TIME = regionLocale;
    };
  };

  services.xserver = {
    enable = false;
    xkb = {
      layout = sys.keyboardLayout or "us";
      variant = "";
    };
  };

  nix.settings = {
    experimental-features = ["nix-command" "flakes"];
    trusted-users = ["root" "@wheel"];
    auto-optimise-store = true;
    pure-eval = false;
    max-jobs = "auto";
    cores = sys.buildCores or 0;
    substituters = [
      "https://cache.nixos.org"
      "https://nix-community.cachix.org"
    ];
    trusted-public-keys = [
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
    ];
    always-allow-substitutes = true;
    use-xdg-base-directories = true;
  };

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than ${sys.autoGcOlderThan or "30d"}";
  };

  documentation = {
    enable = false;
    man.enable = false;
    man.cache.enable = false;
    nixos.enable = false;
    doc.enable = false;
    info.enable = false;
  };

  programs.localsend.enable = true;
}
