{
  lib,
  pkgs,
  ...
}:

{
  imports = [
    ../audio.nix
    ../desktop.nix
    ../fcitx5.nix
    ../../hyprland.nix
    ../../gaming/steam.nix
  ];

  my.profiles.desktop.enable = lib.mkDefault true;

  networking.networkmanager.enable = true;

  users.users.vo.extraGroups = [
    "networkmanager"
    "video"
    "input"
  ];

  xdg.portal = {
    enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
  };

  environment.systemPackages = with pkgs; [
    libva-utils
    vscode
  ];
}
