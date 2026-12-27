{
  lib,
  pkgs,
  ...
}:

{
  imports = [
    ./fish
    ./neovim
    ./tmux.nix
    ./git.nix
    ./gpg.nix
    ./ssh.nix
  ];

  _module.args.theme = lib.mkDefault null;

  hm =
    { config, ... }:
    {
      programs = {
        home-manager.enable = true;
        bat.enable = lib.mkDefault true;
        eza = {
          enable = lib.mkDefault true;
          enableFishIntegration = lib.mkDefault false;
        };
        fzf.enable = lib.mkDefault true;
        starship.enable = lib.mkDefault true;
      };

      home.packages = with pkgs; [
        difftastic
      ];

      xdg = {
        enable = true;
        cacheHome = "${config.home.homeDirectory}/.cache";
      };
    };
}
