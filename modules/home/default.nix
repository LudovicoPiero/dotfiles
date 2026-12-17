{ inputs, pkgs, ... }:

{
  imports = [
    ./firefox
    ./fish.nix
    ./ghostty.nix
    ./git.nix
    ./gpg.nix
    ./mako.nix
    ./neovim
    ./ssh.nix
    ./themes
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
      inputs.self.packages.${stdenv.hostPlatform.system}.monochrome-desktop
    ];
  };
}
