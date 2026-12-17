{ pkgs, theme, ... }: {
  hm.qt = {
    enable = true;
    platformTheme.name = "gtk3";
    style.name = "kvantum";
    kvantum = {
      enable = true;
      themes = [
        (pkgs.catppuccin-kvantum.override {
          variant = theme.flavor;
          inherit (theme) accent;
        })
      ];
      settings.General.theme = theme.portName;
    };
  };
}
