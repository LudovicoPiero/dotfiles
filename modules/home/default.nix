{ inputs, pkgs, ... }:

{
  imports = [
    ./beer.nix
    ./firefox
    ./fish.nix
    # ./ghostty.nix
    ./git.nix
    ./gpg.nix
    ./mako.nix
    ./neovim
    ./ssh.nix
    ./themes
    ./tmux.nix
    ./waybar.nix
    ./xdg.nix
  ];

  hm = {
    programs.home-manager.enable = true;

    home.packages = with pkgs; [
      difftastic
      inputs.self.packages.${stdenv.hostPlatform.system}.albion-online
      inputs.self.packages.${stdenv.hostPlatform.system}.monochrome-desktop
    ];
  };
}
