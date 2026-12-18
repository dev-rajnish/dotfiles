# =============================================================================
#  User ~/.cache Storage Mode (modules/nixos/cache.nix)
#  Driven by settings.features.cacheMode ("tmpfs" | "overlayfs" | "disk")
# =============================================================================
{
  lib,
  pkgs,
  settings,
  ...
}: let
  cacheMode = settings.features.cacheMode or "overlayfs";
  cacheSize = settings.features.cacheTmpfsSize or "4G";
  user = settings.system.username;
  homeDir = "/home/${user}";
  cacheDir = "${homeDir}/.cache";
  lowerDir = "${homeDir}/.cache-lower";
  runDir = "/run/user-cache/${user}";
  upperDir = "${runDir}/upper";
  workDir = "${runDir}/work";
in {
  fileSystems = lib.mkIf (cacheMode == "tmpfs") {
    "${cacheDir}" = {
      device = "tmpfs";
      fsType = "tmpfs";
      options = [
        "mode=0700"
        "uid=${user}"
        "gid=users"
        "size=${cacheSize}"
        "x-gvfs-hide"
      ];
      neededForBoot = false;
    };
  };

  systemd.services."user-cache-overlay" = lib.mkIf (cacheMode == "overlayfs") {
    description = "Mount ~/.cache OverlayFS in RAM";
    wantedBy = ["multi-user.target" "graphical.target"];
    before = ["display-manager.service" "greetd.service" "user@1000.service"];
    after = ["local-fs.target"];
    unitConfig.ConditionPathExists = homeDir;
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart = pkgs.writeShellScript "mount-cache-overlay" ''
        set -euo pipefail
        if [ ! -d "${lowerDir}" ]; then
          if [ -d "${cacheDir}" ] && [ ! -L "${cacheDir}" ]; then
            mv "${cacheDir}" "${lowerDir}"
          else
            mkdir -p "${lowerDir}"
          fi
          chown -R ${user}:users "${lowerDir}"
          chmod 0700 "${lowerDir}"
        fi
        mkdir -p "${cacheDir}"
        chown ${user}:users "${cacheDir}"
        chmod 0700 "${cacheDir}"
        mkdir -p "${upperDir}" "${workDir}"
        chown -R ${user}:users "${runDir}"
        chmod 0700 "${upperDir}" "${workDir}"
        if ! ${pkgs.util-linux}/bin/mountpoint -q "${cacheDir}"; then
          ${pkgs.util-linux}/bin/mount -t overlay overlay \
            -o lowerdir="${lowerDir}",upperdir="${upperDir}",workdir="${workDir}" \
            "${cacheDir}"
        fi
      '';
      ExecStop = pkgs.writeShellScript "unmount-cache-overlay" ''
        if ${pkgs.util-linux}/bin/mountpoint -q "${cacheDir}"; then
          ${pkgs.util-linux}/bin/umount -l "${cacheDir}" || true
        fi
        rm -rf "${runDir}" || true
      '';
    };
  };

  environment.systemPackages = lib.mkIf (cacheMode == "overlayfs") [
    (pkgs.writeShellScriptBin "sync-cache-to-disk" ''
      echo "Syncing RAM upper cache to persistent SSD lower layer..."
      ${pkgs.rsync}/bin/rsync -av --update "${upperDir}/" "${lowerDir}/"
      echo "✔ Cache synced to ${lowerDir}"
    '')
  ];
}
