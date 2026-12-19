{
  inputs,
  pkgs,
  theme,
  ...
}:
let
  inherit (theme) colors;
in
{
  hm = {
    home.packages = [ inputs.beer.packages.${pkgs.stdenv.hostPlatform.system}.beer ];

    xdg.configFile."beer/beer.toml".source = (pkgs.formats.toml { }).generate "beer.toml" {
      main = {
        font = "Iosevka q";
        font-size = 24;
        decorations = "none";
        confirm-close = false;
      };

      cursor = {
        style = "block";
        blink = false;
      };

      # Distinguish tmux pane navigation from unshifted Ctrl keys.
      text-bindings = {
        "Ctrl+Shift+H" = "\\e[9001~";
        "Ctrl+Shift+J" = "\\e[9002~";
        "Ctrl+Shift+K" = "\\e[9003~";
        "Ctrl+Shift+L" = "\\e[9004~";
      };

      tabs = {
        enabled = true;
        hide-when-single = true;
        confirm-close = false;
      };

      colors = with colors; {
        alpha = 1.0;
        background = base;
        foreground = text;
        cursor = rosewater;
        selection-background = surface2;
        selection-foreground = text;
        match-background = yellow;
        match-current-background = peach;
        tab-background = mantle;
        tab-foreground = text;
        tab-active-background = colors.${theme.accent};
        tab-active-foreground = base;
        tab-unread = peach;
        regular = [
          surface1
          red
          green
          yellow
          blue
          pink
          teal
          text
        ];
        bright = [
          surface2
          red
          green
          yellow
          blue
          pink
          teal
          lavender
        ];
      };
    };
  };
}
