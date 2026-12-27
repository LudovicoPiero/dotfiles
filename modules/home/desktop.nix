{
  inputs,
  lib,
  pkgs,
  ...
}:

{
  imports = [
    ./beer.nix
    ./firefox
    # ./ghostty.nix
    ./hyprland
    ./mako.nix
    ./themes
    ./waybar.nix
    ./xdg.nix
  ];

  hm.home.packages = lib.optionals (pkgs.stdenv.hostPlatform.system == "x86_64-linux") [
    inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.albion-online
    inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.monochrome-desktop
  ];
}
