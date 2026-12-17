{ theme, ... }:
let
  inherit (theme) colors;
in
{
  hm.programs = {
    bat = {
      enable = true;
      config.theme = theme.name;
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
          special.foreground = colors.mauve;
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
          purple = colors.mauve;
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
        info = colors.mauve;
        marker = colors.green;
        pointer = colors.rosewater;
        prompt = colors.mauve;
        spinner = colors.teal;
      };
    };

    lazygit = {
      enable = true;
      enableFishIntegration = false;
      settings.gui.theme = {
        activeBorderColor = [
          colors.mauve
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
        cherryPickedCommitFgColor = [ colors.mauve ];
        unstagedChangesColor = [ colors.red ];
        defaultFgColor = [ colors.text ];
      };
    };
  };
}
