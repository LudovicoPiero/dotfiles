{ theme, ... }:
let
  inherit (theme) colors;
in
{
  hm.programs = {
    bat = {
      enable = true;
      config.theme = theme.bat;
    };

    eza = {
      enable = true;
      enableFishIntegration = false; # Keep the existing ls aliases.
      theme = {
        filekinds = {
          normal.foreground = colors.text;
          directory.foreground = colors.blue;
          symlink.foreground = colors.sky;
          executable.foreground = colors.green;
          special.foreground = colors.accent;
        };
        git = {
          new.foreground = colors.green;
          modified.foreground = colors.yellow;
          deleted.foreground = colors.red;
          renamed.foreground = colors.teal;
        };
      };
    };

    starship = {
      enable = true;
      settings = {
        palette = theme.slug;
        palettes.${theme.slug} = {
          inherit (colors)
            red
            green
            yellow
            blue
            ;
          cyan = colors.teal;
          purple = colors.accent;
          magenta = colors.pink;
          white = colors.text;
          black = colors.crust;
        };
      };
    };

    fzf = {
      enable = true;
      colors = {
        bg = colors.base;
        "bg+" = colors.surface0;
        fg = colors.text;
        "fg+" = colors.text;
        hl = colors.red;
        "hl+" = colors.peach;
        border = colors.surface2;
        header = colors.blue;
        info = colors.accent;
        marker = colors.green;
        pointer = colors.rosewater;
        prompt = colors.accent;
        spinner = colors.teal;
      };
    };

    lazygit = {
      enable = true;
      enableFishIntegration = false;
      settings.gui.theme = {
        activeBorderColor = [
          colors.accent
          "bold"
        ];
        inactiveBorderColor = [ colors.surface2 ];
        searchingActiveBorderColor = [
          colors.yellow
          "bold"
        ];
        optionsTextColor = [ colors.blue ];
        selectedLineBgColor = [ colors.surface0 ];
        cherryPickedCommitBgColor = [ colors.surface1 ];
        cherryPickedCommitFgColor = [ colors.accent ];
        unstagedChangesColor = [ colors.red ];
        defaultFgColor = [ colors.text ];
      };
    };
  };
}
