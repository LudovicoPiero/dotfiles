{
  inputs,
  lib,
  pkgs,
  theme,
  ...
}:
let
  inherit (theme) colors hex;
  codeDefaults = pkgs.writeText "vscode-theme.json" (builtins.toJSON theme.vscode.settings);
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
      profiles.default.extensions = lib.optional (theme.vscode.extension != null) theme.vscode.extension;
    };

    fuzzel = {
      enable = true;
      settings.colors = {
        background = "${hex.base}ff";
        text = "${hex.text}ff";
        prompt = "${hex.accent}ff";
        input = "${hex.text}ff";
        match = "${hex.peach}ff";
        selection = "${hex.surface0}ff";
        selection-text = "${hex.text}ff";
        selection-match = "${hex.peach}ff";
        border = "${hex.accent}ff";
      };
    };

    vesktop = {
      enable = true;
      vencord = {
        mutableSettings = true;
        settings.enabledThemes = [ "${theme.vesktop.name}.css" ];
        themes."${theme.vesktop.name}" = theme.vesktop.source;
      };
    };

    # Install the theme without taking ownership of mail profiles or accounts.
    thunderbird = {
      enable = true;
      policies = lib.mkIf (theme.thunderbird != null) {
        ExtensionSettings."${theme.thunderbird.id}" = {
          installation_mode = "normal_installed";
          install_url = "file://${theme.thunderbird.xpi}";
        };
        Preferences."extensions.activeThemeID" = {
          Value = theme.thunderbird.id;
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
        timecode_color = colors.accent;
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
        completion-highlight-bg = colors.accent;
        completion-highlight-fg = colors.crust;
        index-bg = colors.base;
        index-fg = colors.text;
        index-active-bg = colors.surface0;
        index-active-fg = colors.accent;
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
