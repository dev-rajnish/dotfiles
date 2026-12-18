# =============================================================================
#  AMD Laptop Host Profile (modules/hosts/amd.nix)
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

  hardware.cpu.amd.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
  boot.kernelModules = ["kvm-amd"];
  boot.initrd.availableKernelModules = ["nvme" "xhci_pci" "usb_storage" "sd_mod" "sdhci_pci"];
  boot.initrd.kernelModules = lib.mkIf (settings.system.enableEarlyKms or false) ["amdgpu"];

  boot.kernelParams = [
    "amdgpu.sg_display=0"
    "amdgpu.dcdebugmask=0x410"
    "amdgpu.abmlevel=0"
  ];

  services.xserver.videoDrivers = ["amdgpu"];

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = with pkgs; [libva libvdpau-va-gl];
    extraPackages32 = with pkgs.pkgsi686Linux; [libva libvdpau-va-gl];
  };

  # Conexant SN6140 audio initialization
  boot.postBootCommands = ''
    ${pkgs.alsa-utils}/bin/amixer -c Generic_1 sset 'Auto-Mute Mode' 'Disabled' 2>/dev/null || true
    ${pkgs.alsa-utils}/bin/amixer -c Generic_1 sset 'Headphone' unmute 2>/dev/null || true
  '';

  # AMD-specific I2C/USB-C wakeup paths
  systemd.services.disable-amd-platform-wakeups = lib.mkIf (settings.features.enableLidInhibit or false) {
    description = "Disable AMD I2C and USB-C false wakeups from suspend";
    wantedBy = ["sleep.target" "suspend.target"];
    before = ["sleep.target" "suspend.target"];
    script = ''
      for f in /sys/devices/platform/AMDI0010:*/i2c-*/i2c-*/power/wakeup /sys/devices/platform/USBC000:*/power_supply/*/power/wakeup; do
        if [ -f "$f" ]; then
          echo disabled > "$f" || true
        fi
      done
    '';
    serviceConfig.Type = "oneshot";
  };
}
