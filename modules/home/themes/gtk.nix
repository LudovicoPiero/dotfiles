{ pkgs, theme, ... }:
let
  gtkTheme = {
    name = "${theme.portName}-standard";
    package = pkgs.catppuccin-gtk.override {
      variant = theme.flavor;
      accents = [ theme.accent ];
    };
  };
in
{
  programs.dconf.enable = true;

  hm = {
    home.pointerCursor = theme.cursor // {
      enable = true;
      gtk.enable = true;
      hyprcursor.enable = true;
    };

    gtk = {
      enable = true;
      colorScheme = "dark";
      # The native Catppuccin theme provides widget assets for GTK 3 and 4 only.
      gtk2.theme = theme.basixTheme;
      theme = gtkTheme;
      gtk4.theme = gtkTheme;

      font = {
        name = "Inter";
        package = pkgs.inter;
      };

      iconTheme = {
        name = "Papirus-Dark";
        package = pkgs.catppuccin-papirus-folders.override { inherit (theme) flavor accent; };
      };
    };
  };
}
