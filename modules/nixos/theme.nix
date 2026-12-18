# =============================================================================
#  System-Level Stylix Base16 Theme (modules/nixos/theme.nix)
# =============================================================================
{
  pkgs,
  settings,
  ...
}: {
  stylix = {
    enable = true;
    enableReleaseChecks = false;
    autoEnable = false;
    polarity = settings.theme.polarity or "dark";
    base16Scheme = "${pkgs.base16-schemes}/share/themes/${settings.base16Scheme}.yaml";
  };
}
