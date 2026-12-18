# =============================================================================
#  Networking, DNS, Firewall, mDNS & Tailscale (modules/nixos/networking.nix)
# =============================================================================
{settings, ...}: {
  networking = {
    hostName = settings.system.hostname;

    networkmanager = {
      enable = true;
      wifi.backend = "iwd";
      wifi.powersave = false;
      wifi.scanRandMacAddress = false;
      settings = {
        main = {
          dhcp = "internal";
          no-auto-default = "*";
        };
        connectivity.enabled = false;
        device."wifi.scan-rand-mac-address" = false;
      };
    };

    dhcpcd.enable = false;
    nftables.enable = true;

    nameservers = [
      "1.1.1.1"
      "1.0.0.1"
      "8.8.8.8"
      "8.8.4.4"
    ];

    firewall = {
      enable = settings.features.enableFirewall or false;
      allowedTCPPorts = [];
      allowedUDPPorts = [];
      allowPing = true;
    };
  };

  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;
  };

  services.tailscale = {
    enable = settings.features.enableTailscale or false;
    useRoutingFeatures = "client";
  };

  systemd.services.NetworkManager-wait-online.enable = false;
  systemd.network.wait-online.enable = false;
}
