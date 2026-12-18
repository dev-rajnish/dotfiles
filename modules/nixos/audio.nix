# =============================================================================
#  Audio Server (modules/nixos/audio.nix)
# =============================================================================
{...}: {
  security.rtkit.enable = true;

  services.pulseaudio.enable = false;
  services.pipewire = {
    enable = true;
    alsa = {
      enable = true;
      support32Bit = true;
    };
    pulse.enable = true;
    wireplumber = {
      enable = true;
      extraConfig = {
        "10-disable-suspension" = {
          "monitor.alsa.rules" = [
            {
              matches = [
                {"node.name" = "~alsa_input.*";}
                {"node.name" = "~alsa_output.*";}
              ];
              actions.update-props."session.suspend-timeout-seconds" = 0;
            }
          ];
        };
      };
    };
  };
}
