{
  config,
  theme,
  ...
}:
let
  inherit (theme) colors;
in
{
  hm.services.mako = {
    enable = true;
    settings = {
      anchor = "top-right";
      background-color = colors.base;
      border-color = colors.accent;
      border-radius = 8;
      border-size = 2;
      default-timeout = 5000;
      font = "Iosevka q 10";
      icons = true;
      layer = "overlay";
      margin = 10;
      max-visible = 5;
      padding = 10;
      progress-color = "over ${colors.surface1}";
      text-color = colors.text;
      "urgency=critical".border-color = colors.red;
    };
    extraConfig = ''
      include=${config.hm.xdg.configHome}/themes/current/mako
    '';
  };
}
