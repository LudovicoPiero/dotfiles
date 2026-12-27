{ pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
  ];

  my.sops.enable = true;
  sops.age = {
    sshKeyPaths = [ "/home/vo/.ssh/id_ed25519_sops" ];
    keyFile = "/home/vo/.config/sops/age/keys.txt";
  };

  boot.kernelPackages = pkgs.linuxPackages_cachyos;

  hm.wayland.windowManager.hyprland.settings.monitor = {
    output = "eDP-1";
    mode = "2560x1440@165";
    position = "0x0";
    scale = "1";
  };

  boot.initrd.luks.devices."cryptroot".allowDiscards = true;

  networking.hostName = "nixosbtw";

  services = {
    xserver = {
      enable = true;
      videoDrivers = [
        "nvidia"
      ];
      xkb.layout = "jp";
    };

    tailscale = {
      enable = true;
      openFirewall = true;
      useRoutingFeatures = "client";
    };

    fstrim.enable = true;
    thermald.enable = true;
    power-profiles-daemon.enable = true;
    upower.enable = true;
  };

  hardware.nvidia = {
    modesetting.enable = true;
    powerManagement.enable = true;
    powerManagement.finegrained = true;
    open = false;
    branch = "production";
    nvidiaSettings = true;

    prime = {
      intelBusId = "PCI:0@0:2:0";
      nvidiaBusId = "PCI:1@0:0:0";

      offload = {
        enable = true;
        enableOffloadCmd = true;
      };
    };
  };

  environment.sessionVariables = {
    LIBVA_DRIVER_NAME = "iHD";
  };

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
    settings.General.Experimental = true;
  };

  home-manager.users.vo = {
    home = {
      username = "vo";
      homeDirectory = "/home/vo";
      stateVersion = "26.11";
    };
  };

  system.stateVersion = "26.11";
}
