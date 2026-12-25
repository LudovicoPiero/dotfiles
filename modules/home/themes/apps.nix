{
  inputs,
  pkgs,
  theme,
  ...
}:
let
  inherit (theme) colors hex;
  codeDefaults = pkgs.writeText "vscode-theme.json" (
    builtins.toJSON {
      "workbench.colorTheme" = theme.name;
      "workbench.preferredDarkColorTheme" = theme.name;
      "catppuccin.accentColor" = theme.accent;
    }
  );
  thunderbirdTheme = pkgs.catppuccin.override {
    themeList = [ "thunderbird" ];
    variant = theme.flavor;
    inherit (theme) accent;
  };
  thunderbirdThemeId = "{47f5c9df-1d03-5424-ae9e-0613b69a9d2f}";
in
{
  # Seed new VS Code profiles without rewriting existing JSONC settings and comments.
  hm.home.activation.vscodeTheme = inputs.home-manager.lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    settings="''${XDG_CONFIG_HOME:-$HOME/.config}/Code/User/settings.json"
    if [[ ! -e "$settings" && ! -L "$settings" ]]; then
      run install -Dm600 ${codeDefaults} "$settings"
    fi
  '';

  hm.programs = {
    vscode = {
      enable = true;
      package = null; # Installed system-wide.
      profiles.default.extensions = [ pkgs.vscode-extensions.catppuccin.catppuccin-vsc ];
    };

    fuzzel = {
      enable = true;
      settings.colors = {
        background = "${hex.base}ff";
        text = "${hex.text}ff";
        prompt = "${hex.mauve}ff";
        input = "${hex.text}ff";
        match = "${hex.peach}ff";
        selection = "${hex.surface0}ff";
        selection-text = "${hex.text}ff";
        selection-match = "${hex.peach}ff";
        border = "${hex.mauve}ff";
      };
    };

    vesktop = {
      enable = true;
      vencord = {
        mutableSettings = true;
        settings.enabledThemes = [ "${theme.portName}.theme.css" ];
        themes."${theme.portName}.theme" = pkgs.fetchurl {
          url = "https://raw.githubusercontent.com/catppuccin/discord/0d8c7aaea33c655bb9e4c93d352a28f3baa69a75/dist/${theme.portName}.theme.css";
          hash = "sha256-kX6O2wxQpZvCF2RjsP4yH+Ojvijd8KJ/uCVu/VObTOg=";
        };
      };
    };

    # Install the theme without taking ownership of mail profiles or accounts.
    thunderbird = {
      enable = true;
      policies = {
        ExtensionSettings."${thunderbirdThemeId}" = {
          installation_mode = "normal_installed";
          install_url = "file://${thunderbirdTheme}/thunderbird/${theme.flavor}-${theme.accent}.xpi";
        };
        Preferences."extensions.activeThemeID" = {
          Value = thunderbirdThemeId;
          Status = "user";
        };
      };
    };

    imv = {
      enable = true;
      settings.options = {
        background = hex.base;
        overlay_text_color = hex.text;
        overlay_background_color = hex.mantle;
      };
    };

    mpv = {
      enable = true;
      config = {
        osd-color = colors.text;
        osd-outline-color = colors.crust;
        osd-back-color = colors.mantle;
      };
      scriptOpts.osc = {
        background_color = colors.base;
        timecode_color = colors.mauve;
        title_color = colors.text;
        buttons_color = colors.text;
        top_buttons_color = colors.text;
        held_element_color = colors.lavender;
      };
    };

    zathura = {
      enable = true;
      options = {
        default-bg = colors.base;
        default-fg = colors.text;
        statusbar-bg = colors.mantle;
        statusbar-fg = colors.text;
        inputbar-bg = colors.mantle;
        inputbar-fg = colors.text;
        completion-bg = colors.base;
        completion-fg = colors.text;
        completion-highlight-bg = colors.mauve;
        completion-highlight-fg = colors.crust;
        index-bg = colors.base;
        index-fg = colors.text;
        index-active-bg = colors.surface0;
        index-active-fg = colors.mauve;
        notification-error-fg = colors.red;
        notification-warning-fg = colors.yellow;
        # Keep the original document colors until recoloring is toggled.
        recolor-darkcolor = colors.text;
        recolor-lightcolor = colors.base;
      };
    };

    mangohud.enable = true;
  };

  # MangoHud uses file order for the horizontal layout. Home Manager sorts settings by key.
  hm.xdg.configFile."MangoHud/MangoHud.conf".text = ''
    legacy_layout=false
    horizontal
    horizontal_stretch
    position=top-center
    hud_no_margin
    round_corners=0
    background_alpha=0.55
    font_size=18
    table_columns=20

    # GPU
    gpu_stats
    gpu_temp
    gpu_core_clock
    gpu_power
    gpu_color=EF4444

    # VRAM
    vram
    gpu_mem_clock
    vram_color=EF4444

    # CPU
    cpu_stats
    cpu_temp
    cpu_mhz
    cpu_power
    cpu_color=F97316

    # RAM
    ram
    ram_color=3B82F6

    # Engine & FPS
    engine_short_names
    fps
    frametime=0
    fps_metrics=avg,0.01
    frame_timing=1
    frametime_color=F59E0B

    # Proton / Sync info on the far right
    wine
    winesync
    present_mode
  '';
}
