{ pkgs, ... }:

{
  networking.hostName = "nixosbtw";

  time.timeZone = "Asia/Tokyo";

  services = {
    xserver = {
      enable = true;
      videoDrivers = [
        "nvidia"
      ];
      xkb.layout = "jp";
    };

    displayManager.sddm = {
      enable = true;
      wayland.enable = true;
    };

    thermald.enable = true;
    power-profiles-daemon.enable = true;
    upower.enable = true;
  };

  xdg.portal = {
    enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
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

  environment.systemPackages = with pkgs; [
    libva-utils
    vscode
  ];

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];
  nixpkgs.config.allowUnfree = true;

  programs.gnupg.agent = {
    enable = true;
    enableSSHSupport = true;
    pinentryPackage = pkgs.pinentry-curses;
  };

  environment.sessionVariables = {
    LIBVA_DRIVER_NAME = "iHD";
  };
}
