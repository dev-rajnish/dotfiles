# =============================================================================
#  Common Host Defaults (modules/hosts/common.nix)
#  Shared across all NixOS machines
# =============================================================================
{
  lib,
  settings,
  ...
}: {
  nixpkgs.config.allowUnfree = true;
  nixpkgs.hostPlatform = lib.mkDefault (settings.system.system or "x86_64-linux");

  system.stateVersion = settings.system.stateVersion;
  home-manager.users.${settings.system.username}.home.stateVersion = settings.system.stateVersion;

  fileSystems."/" = {
    device = lib.mkDefault "/dev/disk/by-label/nixos";
    fsType = "ext4";
    options = ["noatime" "nodiratime" "lazytime" "commit=300"];
    neededForBoot = true;
  };

  fileSystems."/boot" = {
    device = lib.mkDefault "/dev/disk/by-label/boot";
    fsType = "vfat";
    options = ["fmask=0022" "dmask=0022"];
  };

  swapDevices = [];
}
