{
  inputs,
  lib,
  pkgs,
  theme,
  ...
}:
let
  addons = inputs.firefox-addons.packages.${pkgs.stdenv.hostPlatform.system};
  firefoxTheme = theme.firefox;
in
{
  imports = [
    ./bookmarks.nix
    ./search.nix
    ./settings.nix
  ];

  # Firefox disables themes sideloaded in a profile. Install only this theme
  # through the NixOS policy so the other extensions keep their existing rules.
  programs.firefox.policies.ExtensionSettings = lib.mkIf (firefoxTheme != null) {
    "${firefoxTheme.addonId}" = {
      installation_mode = "normal_installed";
      install_url = "file://${firefoxTheme.src}";
    };
  };

  hm = {
    programs.firefox = {
      enable = true;
      package = null; # Installed system-wide.

      profiles.ludovico = {
        isDefault = true;
        settings = lib.mkIf (firefoxTheme != null) {
          "extensions.activeThemeID" = firefoxTheme.addonId;
        };
        extensions = {
          packages = with addons; [
            ublock-origin
            bitwarden
            vimium
            sponsorblock
          ];
        };
      };
    };
  };
}
