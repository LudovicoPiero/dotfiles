{ pkgs, ... }:

{
  imports = [
    ./audio.nix
    ./core.nix
    ./desktop.nix
    ./fcitx5.nix
    ./users.nix
  ];

  xdg.portal = {
    enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
  };

  environment.systemPackages = with pkgs; [
    libva-utils
    vscode
  ];

  nixpkgs.config.allowUnfree = true;
}
