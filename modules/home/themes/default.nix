{
  inputs,
  pkgs,
  lib,
  ...
}:
let
  inherit (inputs) basix;
  flavor = "mocha";
  accent = "mauve";
  slug = "catppuccin-${flavor}";
  portName = "${slug}-${accent}";
  scheme = basix.schemeData.base24.${slug};
  inherit (scheme) palette;

  # Catppuccin names for the colors in the Base24 scheme.
  hex = builtins.mapAttrs (_: basix.lib.normalizeHex) {
    base = palette.base00;
    mantle = palette.base01;
    surface0 = palette.base02;
    surface1 = palette.base03;
    surface2 = palette.base04;
    text = palette.base05;
    rosewater = palette.base06;
    lavender = palette.base07;
    red = palette.base08;
    peach = palette.base09;
    yellow = palette.base0A;
    green = palette.base0B;
    teal = palette.base0C;
    blue = palette.base0D;
    mauve = palette.base0E;
    crust = palette.base11;
    sky = palette.base15;
    pink = palette.base17;
  };
in
{
  imports = [
    ./apps.nix
    ./gtk.nix
    ./qt.nix
    ./terminal.nix
  ];

  _module.args.theme = {
    inherit
      flavor
      accent
      slug
      portName
      hex
      ;
    inherit (scheme) name;
    colors = builtins.mapAttrs (_: value: "#${value}") hex;
    basixTheme = {
      name = basix.lib.mkThemeName slug;
      package = basix.themePackages.${pkgs.stdenv.hostPlatform.system}.base24.${slug};
    };
    cursor = {
      name = "${portName}-cursors";
      package = pkgs.catppuccin-cursors."${flavor}${lib.toSentenceCase accent}";
      size = 24;
    };
  };
}
