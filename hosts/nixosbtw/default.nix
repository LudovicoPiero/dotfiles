{ lib, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../../modules
    (lib.mkAliasOptionModule [ "hm" ] [ "home-manager" "users" "vo" ])
  ];

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
    settings.General.Experimental = true;
  };

  home-manager.users.vo = {
    home.username = "vo";
    home.homeDirectory = "/home/vo";
    home.stateVersion = "26.11";

    xdg.userDirs = {
      enable = true;
      createDirectories = true;
    };
  };

  system.stateVersion = "26.11";
}
