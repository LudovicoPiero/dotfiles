{
  inputs,
  pkgs,
  lib,
  config,
  ...
}:
let
  palettes = import ./palettes.nix { inherit inputs pkgs lib; };
in
{
  imports = [
    ./apps.nix
    ./gtk.nix
    ./qt.nix
    ./terminal.nix
    ./switcher.nix
  ];

  home-manager.sharedModules = [
    {
      options.themes.active = lib.mkOption {
        type = lib.types.enum (builtins.attrNames palettes);
        default = "catppuccin-mocha";
        description = "Active desktop and terminal theme preset.";
      };
    }
  ];

  _module.args = {
    themes = palettes;
    theme = palettes.${config.hm.themes.active};
  };
}
