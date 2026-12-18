# =============================================================================
#  Intel Laptop Host Profile (modules/hosts/intel.nix)
# =============================================================================
{
  config,
  lib,
  pkgs,
  modulesPath,
  settings,
  ...
}: {
  imports = [
    ./common.nix
    (modulesPath + "/installer/scan/not-detected.nix")
  ];

  hardware.cpu.intel.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
  boot.kernelModules = ["kvm-intel"];
  boot.initrd.availableKernelModules = ["nvme" "xhci_pci" "usb_storage" "sd_mod" "sdhci_pci"];
  boot.initrd.kernelModules = lib.mkIf (settings.system.enableEarlyKms or false) ["i915"];

  services.xserver.videoDrivers = ["modesetting"];

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = with pkgs; [intel-media-driver libvdpau-va-gl];
    extraPackages32 = with pkgs.pkgsi686Linux; [intel-media-driver libvdpau-va-gl];
  };
}
