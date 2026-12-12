{ inputs, pkgs, ... }: {
  services = {
    displayManager.sddm.enable = true;
    displayManager.sddm.wayland.enable = true;

    gvfs.enable = true; # Mount, trash, and other functionalities
    tumbler.enable = true; # Thumbnail support for images

    # Use dbus-broker
    dbus.implementation = "broker";

    pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
      wireplumber = {
        enable = true;

        extraConfig."10-bluetooth-a2dp-only" = {
          "monitor.bluez.properties" = {
            "bluez5.roles" = [
              "a2dp_sink"
              "a2dp_source"
            ];
          };
        };
      };
    };
    gnome.gnome-keyring.enable = true;
  };

  security.rtkit.enable = true;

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
    swaylock.enableGnomeKeyring = true;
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
