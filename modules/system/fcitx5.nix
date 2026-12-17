{
  config,
  pkgs,
  theme,
  ...
}:
let
  layout = config.services.xserver.xkb.layout;
in
{
  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";
    fcitx5 = {
      waylandFrontend = true;
      addons = with pkgs; [
        fcitx5-mozc
        fcitx5-gtk
        catppuccin-fcitx5
      ];
    };
  };

  # Manage just these files so Fcitx can still write its other settings.
  hm.xdg.configFile = {
    "fcitx5/config".text = ''
      [Hotkey/TriggerKeys]
      0=Hiragana_Katakana
    '';

    "fcitx5/profile".text = ''
      [Groups/0]
      Name=Default
      Default Layout=${layout}
      DefaultIM=mozc

      [Groups/0/Items/0]
      Name=keyboard-${layout}

      [Groups/0/Items/1]
      Name=mozc

      [GroupOrder]
      0=Default
    '';

    "fcitx5/conf/classicui.conf".text = ''
      Theme=${theme.portName}
      DarkTheme=${theme.portName}
    '';
  };
}
