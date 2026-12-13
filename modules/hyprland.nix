{ pkgs, inputs, ... }:
let
  packages = inputs.hyprland.packages.${pkgs.stdenv.hostPlatform.system};
in
{
  programs.hyprland = {
    enable = true;
    xwayland.enable = true;
    package = packages.default;
    portalPackage = packages.xdg-desktop-portal-hyprland;
  };

  imports = [ ./home/hyprland ];
}
