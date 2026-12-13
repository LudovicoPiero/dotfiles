{ inputs, pkgs, ... }: {
  services = {
    displayManager.sddm.enable = true;
    displayManager.sddm.wayland.enable = true;

    gvfs.enable = true; # Mount, trash, and other functionalities
    tumbler.enable = true; # Thumbnail support for images

    # Use dbus-broker
    dbus.implementation = "broker";

    gnome.gnome-keyring.enable = true;
  };

  programs = {
    firefox.enable = true;
    thunar = {
      enable = true;
      plugins = with pkgs; [
        thunar-archive-plugin
        thunar-volman
      ];
    };
  };

  security.polkit.enable = true;
  security.pam.services = {
    hyprlock = { };
    sddm.enableGnomeKeyring = true;
  };

  fonts = {
    packages = [
      inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.iosevka-q
      pkgs.inter
      pkgs.noto-fonts-color-emoji
      pkgs.nerd-fonts.symbols-only
    ];

    fontconfig = {
      enable = true;
      defaultFonts = {
        monospace = [
          "Iosevka q"
          "Symbols Nerd Font"
          "Noto Color Emoji"
        ];
        sansSerif = [
          "Inter"
          "Symbols Nerd Font"
          "Noto Color Emoji"
        ];
        serif = [
          "Inter"
          "Symbols Nerd Font"
          "Noto Color Emoji"
        ];
      };
    };
  };

  environment.systemPackages = with pkgs; [
    wget
    teavpn2
    pavucontrol
  ];
}
