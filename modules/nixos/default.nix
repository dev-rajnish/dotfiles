# =============================================================================
#  NixOS Modules Index (modules/nixos/default.nix)
#  Comment out any line below to disable that module.
# =============================================================================
{
  imports = [
    ./system.nix # Users, locale, keyboard layout, nix daemon, localsend
    ./boot.nix # Bootloader, kernel, sysctl, zram, RAM logs/coredumps
    ./cache.nix # ~/.cache tmpfs / overlayfs mode
    ./audio.nix # PipeWire, WirePlumber, rtkit
    ./hardware.nix # Bluetooth, lid inhibit, power, udev, fstrim
    ./networking.nix # NetworkManager, DNS, firewall, Avahi, Tailscale
    ./display.nix # Login manager (tuigreet / ly / gdm) and optional DEs
    ./desktop.nix # Niri, Thunar, polkit, keyring, XDG portals, flatpak
    ./theme.nix # System-level Stylix base16 theme
    ./kanata.nix # Kanata keyboard remapper (kanata.config.kbd)
    ./virtualization.nix # Podman/Distrobox, libvirt/KVM, Waydroid, AppImage
    ./pkgs.nix # Base system packages, fonts, nix-ld
  ];
}
