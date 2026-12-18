# =============================================================================
#  Shared Hardware, Power & Peripherals (modules/nixos/hardware.nix)
#  Host-specific quirks (AMD wakeup paths, audio init) live in modules/hosts/
# =============================================================================
{
  lib,
  settings,
  ...
}: let
  enableBluetooth = settings.features.enableBluetooth or false;
  enableLidInhibit = settings.features.enableLidInhibit or false;
in {
  services = {
    libinput.enable = true;
    fstrim.enable = true;
    udisks2 = {
      enable = true;
      mountOnMedia = true;
    };
    upower.enable = true;
    power-profiles-daemon.enable = true;
    blueman.enable = enableBluetooth;

    udev.extraRules = lib.mkMerge [
      ''SUBSYSTEM=="usb", ATTR{idVendor}=="2717", MODE="0666", GROUP="adbusers"''
      (lib.mkIf enableLidInhibit ''
        ACTION=="add", SUBSYSTEM=="input", ATTR{name}=="Lid Switch", ATTR{inhibited}="1"
      '')
    ];
  };

  hardware.bluetooth = lib.mkIf enableBluetooth {
    enable = true;
    powerOnBoot = true;
    settings = {
      General = {
        Experimental = true;
        FastConnectable = true;
      };
      Policy = {
        AutoEnable = true;
      };
    };
  };

  boot.kernelParams = lib.mkIf enableLidInhibit [
    "acpi.ec_no_wakeup=1"
    "button.lid_init_state=method"
  ];

  services.logind.settings.Login = lib.mkIf enableLidInhibit {
    HandleLidSwitch = "ignore";
    HandleLidSwitchExternalPower = "ignore";
    HandleLidSwitchDocked = "ignore";
    LidSwitchIgnoreInhibited = "no";
    HandlePowerKey = "ignore";
    HandlePowerKeyLongPress = "poweroff";
  };

  systemd.services.disable-lid-touchpad-wakeups = lib.mkIf enableLidInhibit {
    description = "Disable ACPI and I2C sensor false wakeups from suspend";
    wantedBy = ["sleep.target" "suspend.target"];
    before = ["sleep.target" "suspend.target"];
    script = ''
      for f in /sys/class/input/input*/inhibited; do
        dev_dir=$(dirname "$f")
        if [ "$(cat "$dev_dir/name" 2>/dev/null)" = "Lid Switch" ]; then
          echo 1 > "$f" || true
        fi
      done

      for dev in LID0 GPP1 GPP6 GPP7 XHC0 XHC1 XHC2 XHC3 XHC4 GP19; do
        if grep -q "^$dev.*enabled" /proc/acpi/wakeup 2>/dev/null; then
          echo "$dev" > /proc/acpi/wakeup || true
        fi
      done

      for f in /sys/bus/i2c/devices/*/power/wakeup; do
        if [ -f "$f" ]; then
          echo disabled > "$f" || true
        fi
      done
    '';
    serviceConfig.Type = "oneshot";
  };
}
