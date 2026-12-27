{ lib, ... }:

{
  imports = [
    ./core.nix
    ./users.nix
    ./sops.nix
  ];

  options.my.profiles = {
    desktop.enable = lib.mkEnableOption "desktop workstation profile";
    server.enable = lib.mkEnableOption "headless server profile";
  };

  config = {
    nixpkgs.config.allowUnfree = lib.mkDefault true;
  };
}
