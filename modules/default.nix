{ inputs, pkgs, ... }:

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
    ./mako.nix
    ./steam.nix
    ./system.nix
    ./users.nix
    ./waybar.nix
    ./xdg.nix
  ];

  hm = {
    programs.home-manager.enable = true;

    home.packages = with pkgs; [
      lazygit
      difftastic
      vesktop
      inputs.self.packages.${stdenv.hostPlatform.system}.albion-online
    ];
  };

}
