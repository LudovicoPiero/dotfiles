{
  inputs,
  lib,
  pkgs,
  theme,
  themes,
  ...
}:
let
  tomlFormat = pkgs.formats.toml { };

  mkFishColors =
    t:
    let
      inherit (t) hex;
    in
    {
      fish_color_normal = hex.text;
      fish_color_command = hex.blue;
      fish_color_param = hex.text;
      fish_color_keyword = hex.mauve;
      fish_color_quote = hex.green;
      fish_color_redirection = hex.pink;
      fish_color_end = hex.peach;
      fish_color_comment = hex.surface2;
      fish_color_error = hex.red;
      fish_color_gray = hex.surface2;
      fish_color_selection = "--background=${hex.surface0}";
      fish_color_search_match = "--background=${hex.surface0}";
      fish_color_option = hex.yellow;
      fish_color_operator = hex.sky;
      fish_color_escape = hex.pink;
      fish_color_autosuggestion = hex.surface2;
      fish_color_cancel = hex.red;
      fish_color_cwd = hex.blue;
      fish_color_user = hex.teal;
      fish_color_host = hex.blue;
      fish_color_host_remote = hex.green;
      fish_color_status = hex.red;
      fish_pager_color_progress = hex.surface2;
      fish_pager_color_prefix = hex.accent;
      fish_pager_color_completion = hex.text;
      fish_pager_color_description = hex.surface2;
      fish_pager_color_selected_background = "--background=${hex.surface0}";
    };

  mkFishThemeFile =
    t: lib.concatStringsSep "\n" (lib.mapAttrsToList (k: v: "${k} ${v}") (mkFishColors t));

  mkFzfOpts =
    t:
    let
      inherit (t) colors;
      pairs = [
        "bg:${colors.base}"
        "bg+:${colors.surface0}"
        "fg:${colors.text}"
        "fg+:${colors.text}"
        "hl:${colors.red}"
        "hl+:${colors.peach}"
        "border:${colors.surface2}"
        "header:${colors.blue}"
        "info:${colors.accent}"
        "marker:${colors.green}"
        "pointer:${colors.rosewater}"
        "prompt:${colors.accent}"
        "spinner:${colors.teal}"
      ];
    in
    "--color=" + lib.concatStringsSep "," pairs;

  mkThemeBundle =
    slug: t:
    let
      inherit (t) colors hex ansi;
      beerColors = tomlFormat.generate "${slug}-beer.toml" {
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
          tab-active-background = accent;
          tab-active-foreground = base;
          tab-unread = peach;
          inherit (ansi) regular bright;
        };
      };

      ghosttyPalette =
        lib.imap0 (i: color: "palette = ${toString i}=${color}") ansi.regular
        ++ lib.imap0 (i: color: "palette = ${toString (i + 8)}=${color}") ansi.bright;

      neovimLua =
        if t.neovim.colorscheme != null then
          ''
            vim.cmd.colorscheme("${t.neovim.colorscheme}")
          ''
        else
          ''
            require("mini.base16").setup({
              palette = ${lib.generators.toLua { } t.base16},
            })
          '';

      fishSet =
        scope:
        lib.concatStringsSep "\n" (lib.mapAttrsToList (k: v: "set ${scope} ${k} ${v}") (mkFishColors t));
    in
    pkgs.runCommand "theme-bundle-${slug}" { } ''
      mkdir -p "$out"

      cat > "$out/meta.env" <<'EOF'
      THEME_SLUG=${lib.escapeShellArg slug}
      THEME_NAME=${lib.escapeShellArg t.name}
      GTK_THEME=${lib.escapeShellArg t.gtk.name}
      EOF

      cat > "$out/hyprland.lua" <<'EOF'
      hl.config({
        general = {
          col = {
            active_border = {
              colors = {
                "rgba(${hex.accent}ee)",
                "rgba(${hex.accent2}ee)",
              },
              angle = 45,
            },
            inactive_border = "rgba(${hex.surface1}aa)",
          },
        },
        decoration = {
          shadow = {
            color = "rgba(${hex.crust}ee)",
          },
        },
      })
      EOF

      cat > "$out/waybar.css" <<'EOF'
      @define-color base ${colors.base};
      @define-color text ${colors.text};
      @define-color surface0 ${colors.surface0};
      @define-color accent ${colors.accent};
      @define-color crust ${colors.crust};
      @define-color red ${colors.red};
      @define-color green ${colors.green};
      @define-color yellow ${colors.yellow};
      @define-color peach ${colors.peach};
      EOF

      cat > "$out/mako" <<'EOF'
      background-color=${colors.base}
      border-color=${colors.accent}
      progress-color=over ${colors.surface1}
      text-color=${colors.text}

      [urgency=critical]
      border-color=${colors.red}
      EOF

      cp ${beerColors} "$out/beer.toml"

      cat > "$out/ghostty" <<'EOF'
      background = ${colors.base}
      foreground = ${colors.text}
      cursor-color = ${colors.rosewater}
      selection-background = ${colors.surface2}
      selection-foreground = ${colors.text}
      ${lib.concatStringsSep "\n" ghosttyPalette}
      EOF

      cat > "$out/tmux.conf" <<'EOF'
      set -g status-style 'bg=${colors.mantle},fg=${colors.text}'
      set -g status-left '#[bg=${colors.accent},fg=${colors.base},bold] #S #[default] '
      setw -g window-status-current-format '#[fg=${colors.accent},bold] #I #W#{?window_zoomed_flag, Z,} '
      set -g pane-border-style 'fg=${colors.surface1}'
      set -g pane-active-border-style 'fg=${colors.accent}'
      EOF

      cat > "$out/fish.fish" <<'EOF'
      ${fishSet "-g"}
      set -gx BAT_THEME ${lib.escapeShellArg t.bat}
      set -gx FZF_DEFAULT_OPTS ${lib.escapeShellArg (mkFzfOpts t)}
      EOF

      cat > "$out/fish-universal.fish" <<'EOF'
      ${fishSet "-U"}
      set -Ux BAT_THEME ${lib.escapeShellArg t.bat}
      set -Ux FZF_DEFAULT_OPTS ${lib.escapeShellArg (mkFzfOpts t)}
      EOF

      cat > "$out/neovim.lua" <<'EOF'
      ${neovimLua}
      EOF
    '';

  themeBundles = pkgs.linkFarm "theme-bundles" (
    lib.mapAttrsToList (slug: t: {
      name = slug;
      path = mkThemeBundle slug t;
    }) themes
  );

  themeSwitch = pkgs.writeShellApplication {
    name = "theme-switch";
    runtimeInputs = [
      pkgs.coreutils
      pkgs.findutils
      pkgs.procps
      pkgs.libnotify
    ];
    text = ''
      set -euo pipefail

      bundles="${themeBundles}"
      config_home="''${XDG_CONFIG_HOME:-$HOME/.config}"
      state_dir="$config_home/themes"
      current="$state_dir/current"

      current_slug() {
        if [[ -r "$current/meta.env" ]]; then
          # shellcheck disable=SC1091
          source "$current/meta.env"
          printf '%s\n' "$THEME_SLUG"
        fi
      }

      list_themes() {
        local active
        active="$(current_slug || true)"
        for dir in "$bundles"/*; do
          local slug
          slug="$(basename "$dir")"
          if [[ "$slug" == "$active" ]]; then
            printf '* %s\n' "$slug"
          else
            printf '  %s\n' "$slug"
          fi
        done
      }

      usage() {
        printf 'Usage: theme-switch [<theme> | --list | --current | --menu]\n'
      }

      target="''${1:-}"
      case "$target" in
        ""|-l|--list)
          list_themes
          exit 0
          ;;
        --current)
          current_slug
          exit 0
          ;;
        -h|--help)
          usage
          exit 0
          ;;
        --menu)
          if ! command -v fuzzel >/dev/null 2>&1; then
            printf 'theme-switch: fuzzel not found in PATH\n' >&2
            exit 1
          fi
          target="$(find "$bundles" -mindepth 1 -maxdepth 1 -printf '%f\n' | sort | fuzzel --dmenu --prompt 'Theme: ')" || exit 0
          [[ -n "$target" ]] || exit 0
          ;;
      esac

      if [[ ! -d "$bundles/$target" ]]; then
        printf 'theme-switch: unknown theme %q\n' "$target" >&2
        printf 'Available themes:\n' >&2
        list_themes >&2
        exit 1
      fi

      mkdir -p "$state_dir" "$config_home/beer/beer.d"
      ln -sfn "$bundles/$target" "$current"
      ln -sfn "$current/beer.toml" "$config_home/beer/beer.d/99-theme.toml"

      # shellcheck disable=SC1091
      source "$current/meta.env"

      if command -v hyprctl >/dev/null 2>&1 && [[ -n "''${HYPRLAND_INSTANCE_SIGNATURE:-}" ]]; then
        hyprctl reload >/dev/null 2>&1 || true
      fi

      if command -v makoctl >/dev/null 2>&1 && pgrep -x mako >/dev/null 2>&1; then
        makoctl reload >/dev/null 2>&1 || true
      fi

      if pgrep -x waybar >/dev/null 2>&1; then
        pkill -SIGUSR2 -x waybar || true
      fi

      if pgrep -x beer >/dev/null 2>&1; then
        pkill -SIGUSR1 -x beer || true
      fi

      pkill -SIGUSR2 -x ghostty 2>/dev/null || true
      pkill -SIGUSR2 -x .ghostty-wrapped 2>/dev/null || true

      if command -v tmux >/dev/null 2>&1 && tmux list-sessions >/dev/null 2>&1; then
        tmux source-file "$current/tmux.conf" >/dev/null 2>&1 || true
      fi

      if command -v fish >/dev/null 2>&1; then
        fish -c "source '$current/fish-universal.fish'" >/dev/null 2>&1 || true
      fi

      if command -v nvim >/dev/null 2>&1; then
        runtime_dir="''${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
        for sock in "$runtime_dir"/nvim.*.0; do
          [[ -S "$sock" ]] || continue
          nvim --server "$sock" --remote-expr 'v:lua.reload_theme()' >/dev/null 2>&1 || true
        done
      fi

      if command -v gsettings >/dev/null 2>&1 && [[ -n "''${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
        gsettings set org.gnome.desktop.interface gtk-theme "$GTK_THEME" >/dev/null 2>&1 || true
      fi

      if [[ -n "''${WAYLAND_DISPLAY:-''${DISPLAY:-}}" ]]; then
        notify-send -a Theme "Theme switched" "$THEME_NAME" >/dev/null 2>&1 || true
      fi

      printf 'Switched theme to %s (%s)\n' "$THEME_NAME" "$THEME_SLUG"
    '';
  };
in
{
  hm = {
    home.packages = [ themeSwitch ];

    xdg.configFile = lib.mapAttrs' (
      slug: t: lib.nameValuePair "fish/themes/${slug}.theme" { text = mkFishThemeFile t; }
    ) themes;

    home.activation.themeState = inputs.home-manager.lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      config_home="''${XDG_CONFIG_HOME:-$HOME/.config}"
      state_dir="$config_home/themes"
      declared="$state_dir/.declared"
      current="$state_dir/current"

      run mkdir -p "$state_dir" "$config_home/beer/beer.d"
      if [[ ! -e "$current" || ! -f "$declared" || "$(cat "$declared")" != ${lib.escapeShellArg theme.slug} ]]; then
        run ln -sfn "${themeBundles}/${theme.slug}" "$current"
        if [[ -z "''${DRY_RUN:-}" ]]; then
          printf '%s\n' ${lib.escapeShellArg theme.slug} > "$declared"
        fi
      fi
      run ln -sfn "$current/beer.toml" "$config_home/beer/beer.d/99-theme.toml"
    '';
  };
}
