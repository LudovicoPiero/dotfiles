{
  lib,
  theme,
  themes,
  ...
}:
{
  hm.qt = {
    enable = true;
    platformTheme.name = "gtk3";
    style.name = "kvantum";
    kvantum = {
      enable = true;
      themes = lib.unique (map (t: t.kvantum.package) (builtins.attrValues themes));
      settings.General.theme = theme.kvantum.name;
    };
  };
}
