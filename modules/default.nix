{ pkgs, ... }:

{
  imports = [
    ./firefox
    ./neovim
    ./themes

    ./core.nix
    ./desktop.nix
    ./fish.nix
    ./ghostty.nix
    ./git.nix
    ./gpg.nix
    ./hyprland.nix
    ./steam.nix
    ./waybar.nix

  ];

  hm = {
    programs.home-manager.enable = true;

    home.packages = with pkgs; [
      lazygit
      difftastic
      vesktop
    ];
  };

}
