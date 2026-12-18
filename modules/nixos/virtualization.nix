# =============================================================================
#  Virtualization & Containers (modules/nixos/virtualization.nix)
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
  enableDistrobox = features.enableDistrobox or true;
  enableLibvirt = features.enableLibvirt or true;
  enableWaydroid = features.enableWaydroid or false;
  enableAppImage = features.enableAppImage or true;
in {
  virtualisation.podman = lib.mkIf enableDistrobox {
    enable = true;
    dockerCompat = true;
    defaultNetwork.settings.dns_enabled = true;
  };
  virtualisation.containers.enable = lib.mkIf enableDistrobox true;

  boot.kernelModules =
    (lib.optionals enableLibvirt ["virtiofs" "9p" "9pnet" "9pnet_virtio"])
    ++ (lib.optionals enableAppImage ["fuse"]);

  virtualisation.libvirtd = lib.mkIf enableLibvirt {
    enable = true;
    onBoot = "ignore";
    onShutdown = "shutdown";
    qemu = {
      package = pkgs.qemu_kvm;
      runAsRoot = true;
      swtpm.enable = true;
    };
  };

  systemd.services.libvirtd.wantedBy = lib.mkIf enableLibvirt (lib.mkForce []);
  virtualisation.spiceUSBRedirection.enable = enableLibvirt;
  services.spice-vdagentd.enable = false;
  programs.virt-manager.enable = enableLibvirt;

  environment.systemPackages =
    (lib.optionals enableDistrobox (with pkgs; [distrobox podman]))
    ++ (lib.optionals enableLibvirt (with pkgs; [virt-viewer virtiofsd usbredir usbutils]))
    ++ (lib.optionals enableAppImage (with pkgs; [appimage-run squashfsTools fuse3]));

  virtualisation.waydroid = lib.mkIf enableWaydroid {
    enable = true;
    package =
      if config.networking.nftables.enable
      then pkgs.waydroid-nftables
      else pkgs.waydroid;
  };
  systemd.services.waydroid-container.environment.LXC_USE_NFT = lib.mkIf enableWaydroid "true";

  programs.appimage = lib.mkIf enableAppImage {
    enable = true;
    binfmt = true;
    package = pkgs.appimage-run;
  };
  programs.fuse.userAllowOther = lib.mkIf enableAppImage true;

  virtualisation.vmVariant = {
    virtualisation = {
      memorySize = 4096;
      cores = 4;
    };
    users.users.${settings.system.username}.initialPassword = settings.system.username;
  };
}
