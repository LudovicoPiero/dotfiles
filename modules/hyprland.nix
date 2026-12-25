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

  hm.services.hyprpolkitagent.enable = true;

  imports = [ ./home/hyprland ];
}
