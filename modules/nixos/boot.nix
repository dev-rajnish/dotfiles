# =============================================================================
#  Boot, Kernel, Swap & RAM Logs (modules/nixos/boot.nix)
# =============================================================================
{pkgs, ...}: {
  boot = {
    loader = {
      systemd-boot.enable = true;
      timeout = 1;
      efi.canTouchEfiVariables = true;
    };
    kernelModules = [];
    consoleLogLevel = 3;
    kernelParams = [
      "quiet"
      "loglevel=3"
      "udev.log_level=3"
      "rd.systemd.show_status=auto"
      "vt.global_cursor_default=0"
      "systemd.swap=0"
    ];
    kernelPackages = pkgs.linuxPackages_latest;
    kernel.sysctl = {
      "vm.dirty_writeback_centisecs" = 6000;
      "vm.dirty_expire_centisecs" = 6000;
      "vm.vfs_cache_pressure" = 20;
      "vm.dirty_background_ratio" = 15;
      "vm.dirty_ratio" = 30;
      "vm.swappiness" = 180;
      "vm.laptop_mode" = 5;
    };
    tmp = {
      tmpfsHugeMemoryPages = "always";
      useZram = true;
    };
  };

  console = {
    enable = true;
    packages = [pkgs.terminus_font];
    font = "ter-v32n";
  };

  zramSwap = {
    enable = true;
    algorithm = "zstd";
    memoryPercent = 100;
    priority = 100;
  };

  # Store crash dumps and logs in RAM to reduce SSD writes
  systemd.coredump = {
    enable = true;
    settings.Coredump = {
      Storage = "memory";
      ProcessSizeMax = "500M";
      ExternalSizeMax = "500M";
      JournalSizeMax = "50M";
      MaxUse = "250M";
    };
  };

  fileSystems."/var/lib/systemd/coredump" = {
    device = "tmpfs";
    fsType = "tmpfs";
    options = ["mode=0755" "size=500M" "x-gvfs-hide"];
    neededForBoot = false;
  };

  fileSystems."/var/log" = {
    device = "tmpfs";
    fsType = "tmpfs";
    options = ["mode=0755" "size=100M" "x-gvfs-hide"];
    neededForBoot = false;
  };

  services.journald.settings.Journal = {
    Storage = "volatile";
    RuntimeMaxUse = "32M";
    RateLimitIntervalSec = "30s";
    RateLimitBurst = 1000;
  };

  systemd.services."systemd-backlight@".enable = false;
  systemd.settings.Manager = {
    DefaultTimeoutStopSec = "2s";
  };

  systemd.services."journal-flush-on-shutdown" = {
    description = "Flush in-memory journal logs to SSD on shutdown";
    wantedBy = ["multi-user.target"];
    after = ["systemd-journald.service"];
    unitConfig.DefaultDependencies = "no";
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart = "${pkgs.coreutils}/bin/mkdir -p /var/log/journal /run/log/journal";
      ExecStop = pkgs.writeShellScript "journal-shutdown-sync" ''
        set -euo pipefail
        if [ -d "/run/log/journal" ]; then
          ${pkgs.coreutils}/bin/mkdir -p /var/log/journal
          ${pkgs.rsync}/bin/rsync -a /run/log/journal/ /var/log/journal/ 2>/dev/null || true
        fi
      '';
      TimeoutStopSec = "5s";
    };
  };
}
