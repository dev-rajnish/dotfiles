# =============================================================================
#  Git Configuration (modules/home/git.nix)
# =============================================================================
{settings, ...}: {
  programs.git = {
    enable = true;
    settings = {
      user = {
        name = settings.system.ghUsername;
        email = settings.system.ghEmail;
      };
      init.defaultBranch = "main";
      push.autoSetupRemote = true;
      pull.rebase = false;
      credential.helper = "store";
      merge.conflictstyle = "diff3";
      diff.algorithm = "histogram";
    };
  };
}
