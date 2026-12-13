{
  lib,
  pkgs,
  inputs,
  ...
}:
let
  lua = lib.generators.mkLuaInline;

  hyprlandPackages = inputs.hyprland.packages.${pkgs.stdenv.hostPlatform.system};
  hyprlandPackage = hyprlandPackages.default;
  hyprlandPortalPackage = hyprlandPackages.xdg-desktop-portal-hyprland;

  terminal = lib.getExe pkgs.ghostty;
  fileManager = lib.getExe pkgs.thunar;
  menu = lib.getExe pkgs.fuzzel;
  cliphistBin = lib.getExe pkgs.cliphist;
  wlCopy = lib.getExe' pkgs.wl-clipboard "wl-copy";
  wlPaste = lib.getExe' pkgs.wl-clipboard "wl-paste";
  grimBin = lib.getExe pkgs.grim;
  slurpBin = lib.getExe pkgs.slurp;
  hyprlockBin = lib.getExe pkgs.hyprlock;
  makoBin = lib.getExe pkgs.mako;
  swaybgBin = lib.getExe pkgs.swaybg;
  hyprshutdownBin = lib.getExe pkgs.hyprshutdown;
  waybarBin = lib.getExe pkgs.waybar;
  # Home Manager represents positional Lua arguments with _args.
  args = first: second: {
    _args = [
      first
      second
    ];
  };
  curve =
    name: x1: y1: x2: y2:
    args name {
      type = "bezier";
      points = [
        [
          x1
          y1
        ]
        [
          x2
          y2
        ]
      ];
    };
  animation = leaf: speed: bezier: {
    inherit leaf speed bezier;
    enabled = true;
  };

  screenshot = pkgs.writeShellScript "screenshot" ''
    set -euo pipefail
    options=()
    if [[ "$1" != screen ]]; then
      geometry="$(${slurpBin})" || exit 0
      options=(-g "$geometry")
    fi

    if [[ "$1" == copy ]]; then
      ${grimBin} "''${options[@]}" - | ${wlCopy} -t image/png
      message="Copied to clipboard"
    else
      dir="''${XDG_SCREENSHOT_DIR:-$HOME/Pictures/Screenshots}"
      mkdir -p "$dir"
      file="$dir/Screenshot-$(date +%Y-%m-%d_%H-%M-%S-%N).png"
      ${grimBin} "''${options[@]}" "$file"
      ${wlCopy} -t image/png < "$file"
      message="Copied to clipboard and saved to $file"
    fi

    ${pkgs.libnotify}/bin/notify-send -a Screenshot "Screenshot taken" "$message"
  '';

  powerMenu = lib.concatStrings [
    ''printf 'Lock\\nLogout\\nReboot\\nShutdown' ''
    "| ${menu} --dmenu "
    ''| xargs -I{} sh -c 'case \"{}\" in ''
    "Lock) ${hyprlockBin};; "
    "Logout) ${hyprshutdownBin};; "
    "Reboot) systemctl reboot;; "
    "Shutdown) systemctl poweroff;; "
    "esac'"
  ];

  super = key: lua ''mainMod .. " + ${key}"'';
  bind = key: action: args (super key) (lua "hl.dsp.${action}");
  mouseBind = key: action: {
    _args = [
      (super key)
      (lua "hl.dsp.${action}")
      { mouse = true; }
    ];
  };
  mediaBind = options: key: command: {
    _args = [
      key
      (lua ''hl.dsp.exec_cmd("${command}")'')
      ({ locked = true; } // options)
    ];
  };
  repeatBind = mediaBind { repeating = true; };
  playerBind = mediaBind { };

  directionBinds = makeBind: [
    (makeBind "h" "left")
    (makeBind "j" "down")
    (makeBind "k" "up")
    (makeBind "l" "right")
    (makeBind "Left" "left")
    (makeBind "Down" "down")
    (makeBind "Up" "up")
    (makeBind "Right" "right")
  ];

  workspaceBinds =
    i:
    let
      key = toString (lib.mod i 10);
      ws = toString i;
    in
    [
      (bind key "focus({ workspace = ${ws} })")
      (bind "SHIFT + ${key}" "window.move({ workspace = ${ws} })")
    ];
in
{
  programs.hyprland = {
    enable = true;
    xwayland.enable = true;
    package = hyprlandPackage;
    portalPackage = hyprlandPortalPackage;
  };

  hm = {
    home.packages = with pkgs; [
      cliphist
      rose-pine-hyprcursor
    ];

    wayland.windowManager.hyprland = {
      enable = true;
      configType = "lua";
      package = hyprlandPackage;
      portalPackage = hyprlandPortalPackage;
      systemd.enable = false;

      settings = {
        terminal._var = terminal;
        fileManager._var = fileManager;
        menu._var = menu;
        mainMod._var = "SUPER";

        monitor = {
          output = "eDP-1";
          mode = "2560x1440@165";
          position = "0x0";
          scale = "1";
        };

        env = [
          (args "XCURSOR_SIZE" "24")
          (args "HYPRCURSOR_THEME" "rose-pine-hyprcursor")
          (args "HYPRCURSOR_SIZE" "24")
        ];

        on = {
          _args = [
            "hyprland.start"
            (lua ''
              function()
                hl.exec_cmd("${makoBin}")
                hl.exec_cmd("${waybarBin}")
                hl.exec_cmd("${swaybgBin} -i $HOME/Pictures/Wallpaper/Minato-Aqua-Dark.png -m fill")
                hl.exec_cmd("fcitx5 -d")
                hl.exec_cmd("${wlPaste} --type text --watch ${cliphistBin} store")
                hl.exec_cmd("${wlPaste} --type image --watch ${cliphistBin} store")
              end
            '')
          ];
        };

        config = [
          {
            general = {
              gaps_in = 2;
              gaps_out = 2;
              border_size = 2;
              col = {
                active_border = {
                  colors = [
                    "rgba(33ccffee)"
                    "rgba(00ff99ee)"
                  ];
                  angle = 45;
                };
                inactive_border = "rgba(595959aa)";
              };
              resize_on_border = false;
              allow_tearing = false;
              layout = "dwindle";
            };

            decoration = {
              rounding = 0;
              active_opacity = 1.0;
              inactive_opacity = 1.0;
              shadow.enabled = false;
              blur.enabled = false;
            };

            animations.enabled = true;
            dwindle.preserve_split = true;

            misc = {
              force_default_wallpaper = 0;
              disable_hyprland_logo = true;
              focus_on_activate = true;
            };

            cursor.warp_on_change_workspace = 1;

            input = {
              kb_layout = "jp";
              repeat_delay = 300;
              repeat_rate = 30;
              follow_mouse = 1;
              sensitivity = 0;

              touchpad = {
                tap_to_click = true;
                natural_scroll = true;
                middle_button_emulation = true;
                disable_while_typing = true;
              };
            };
          }
        ];

        curve = [
          (curve "easeOutQuint" 0.23 1 0.32 1)
          (curve "almostLinear" 0.5 0.5 0.75 1)
          (curve "quick" 0.15 0 0.1 1)
        ];

        animation = [
          (animation "global" 10 "default")
          (animation "border" 5.39 "easeOutQuint")
          (animation "windows" 4.79 "easeOutQuint")
          (animation "windowsIn" 4.1 "easeOutQuint" // { style = "popin 87%"; })
          (animation "windowsOut" 1.49 "quick" // { style = "popin 87%"; })
          (animation "fade" 3.03 "quick")
          (animation "workspaces" 1.94 "almostLinear" // { style = "fade"; })
        ];

        gesture = {
          fingers = 3;
          direction = "horizontal";
          action = "workspace";
        };

        bind = [

          # Launchers and clipboard
          (bind "Return" "exec_cmd(terminal)")
          (bind "E" "exec_cmd(fileManager)")
          (bind "P" "exec_cmd(menu)")
          (bind "SHIFT + P" ''exec_cmd("${cliphistBin} list | ${menu} --dmenu | ${cliphistBin} decode | ${wlCopy}")'')

          # Window management
          (bind "W" "window.close()")
          (bind "F" "window.fullscreen(0)")
          (bind "space" ''window.float({ action = "toggle" })'')
          (bind "V" ''layout("togglesplit")'')
          (bind "S" "window.pseudo()")

          # Session
          (bind "SHIFT + C" ''exec_cmd("hyprctl reload")'')
          (bind "SHIFT + E" ''exec_cmd("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'")'')
          (bind "X" ''exec_cmd("${powerMenu}")'')

          # Print copies only. Ctrl and Alt also save a PNG.
          (args "Print" (lua ''hl.dsp.exec_cmd("${screenshot} copy")''))
          (args "CTRL + Print" (lua ''hl.dsp.exec_cmd("${screenshot} region")''))
          (args "ALT + Print" (lua ''hl.dsp.exec_cmd("${screenshot} screen")''))
        ]
        ++ directionBinds (key: direction: bind key ''focus({ direction = "${direction}" })'')
        ++ directionBinds (
          key: direction: bind "SHIFT + ${key}" ''window.swap({ direction = "${direction}" })''
        )
        ++ [

          # Special workspace
          (bind "Q" ''workspace.toggle_special("magic")'')
          (bind "SHIFT + Q" ''window.move({ workspace = "special:magic" })'')
          (bind "minus" ''workspace.toggle_special("magic")'')
          (bind "SHIFT + minus" ''window.move({ workspace = "special:magic" })'')

          # Mouse and resize mode
          (bind "mouse_down" ''focus({ workspace = "e+1" })'')
          (bind "mouse_up" ''focus({ workspace = "e-1" })'')
          (mouseBind "mouse:272" "window.drag()")
          (mouseBind "mouse:273" "window.resize()")
          (bind "R" ''submap("resize")'')

          # Volume and brightness
          (repeatBind "XF86AudioRaiseVolume" "wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%+")
          (repeatBind "XF86AudioLowerVolume" "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-")
          (repeatBind "XF86AudioMute" "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle")
          (repeatBind "XF86AudioMicMute" "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle")
          (repeatBind "XF86MonBrightnessUp" "brightnessctl -e4 -n2 set 5%+")
          (repeatBind "XF86MonBrightnessDown" "brightnessctl -e4 -n2 set 5%-")

          # Playback
          (playerBind "XF86AudioNext" "playerctl next")
          (playerBind "XF86AudioPause" "playerctl play-pause")
          (playerBind "XF86AudioPlay" "playerctl play-pause")
          (playerBind "XF86AudioPrev" "playerctl previous")
        ]
        ++ lib.concatMap workspaceBinds (lib.range 1 10);

        define_submap = {
          _args = [
            "resize"
            (lua ''
              function()
                hl.bind("h", hl.dsp.window.resize({ x = -10, y = 0, relative = true }), { repeating = true })
                hl.bind("j", hl.dsp.window.resize({ x = 0, y = 10, relative = true }), { repeating = true })
                hl.bind("k", hl.dsp.window.resize({ x = 0, y = -10, relative = true }), { repeating = true })
                hl.bind("l", hl.dsp.window.resize({ x = 10, y = 0, relative = true }), { repeating = true })
                hl.bind("Left", hl.dsp.window.resize({ x = -10, y = 0, relative = true }), { repeating = true })
                hl.bind("Down", hl.dsp.window.resize({ x = 0, y = 10, relative = true }), { repeating = true })
                hl.bind("Up", hl.dsp.window.resize({ x = 0, y = -10, relative = true }), { repeating = true })
                hl.bind("Right", hl.dsp.window.resize({ x = 10, y = 0, relative = true }), { repeating = true })
                hl.bind("Escape", hl.dsp.submap("reset"))
                hl.bind("Return", hl.dsp.submap("reset"))
              end
            '')
          ];
        };

        window_rule = [
          {
            name = "inhibit-idle-in-fullscreen";
            match.class = ".*";
            idle_inhibit = "fullscreen";
          }
          {
            name = "suppress-maximize-events";
            match.class = ".*";
            suppress_event = "maximize";
          }
          {
            name = "fix-xwayland-drags";
            match = {
              class = "^$";
              title = "^$";
              xwayland = true;
              float = true;
              fullscreen = false;
              pin = false;
            };
            no_focus = true;
          }
          {
            name = "youtube-fullscreen";
            match = {
              class = "^(Chromium-browser|Brave-browser|firefox|Firefox|zen|Zen|floorp|Floorp|Google-chrome|chrome)$";
              title = "(?i).*youtube.*";
            };
            fullscreen = true;
          }
          {
            name = "firefox-sharing-indicator";
            match = {
              class = "^firefox$";
              title = "^Firefox — Sharing Indicator$";
            };
            float = true;
          }
          {
            name = "ws1-jetbrains";
            match.class = "(?i)^jetbrains-";
            workspace = 1;
          }
          {
            name = "ws6-albion";
            match.class = "^(Albion Online Launcher|Albion-Online)$";
            workspace = 6;
          }
          {
            name = "ws6-steam";
            match.class = "(?i)^Steam$";
            workspace = 6;
          }
          {
            name = "ws6-steam-signin";
            match.title = "^Sign in to Steam$";
            workspace = 6;
          }
          {
            name = "steam-popups-float";
            match = {
              class = "^Steam$";
              title = "^(Friends|Steam - News|.* - Chat|Settings|.* - event started|.* CD key|Steam - Self Updater|Screenshot Uploader|Steam Guard - Computer Authorization Required)$";
            };
            float = true;
          }
          {
            name = "steam-keyboard-float";
            match.title = "^Steam Keyboard$";
            float = true;
          }
          {
            name = "steam-empty-title-nofocus";
            match = {
              class = "^Steam$";
              title = "^$";
            };
            no_focus = true;
          }
          {
            name = "ws1-foobar2000";
            match.class = "^foobar2000\\.exe$";
            workspace = 1;
            tile = true;
          }
          {
            name = "ws2-browsers";
            match.class = "(?i)^(firefox|floorp|zen|brave-browser|chromium-browser|google-chrome|chrome)$";
            workspace = 2;
          }
          {
            name = "ws3-vesktop";
            match.class = "^[Vv]esktop$";
            workspace = 3;
          }
          {
            name = "ws3-discord-phoenix";
            match.class = "com.discord.libdiscord";
            workspace = 3;
          }
          {
            name = "ws4-telegram";
            match.class = "^(TelegramDesktop|telegram-desktop)$";
            workspace = 4;
          }
          {
            name = "telegram-media-float";
            match = {
              class = "^(TelegramDesktop|telegram-desktop)$";
              title = "^Media viewer$";
            };
            float = true;
          }
          {
            name = "ws7-qbittorrent";
            match.class = "^(qbittorrent|org\\.qbittorrent\\.qbittorrent)$";
            workspace = 7;
          }
          {
            name = "ws9-music";
            match.class = "^([Ss]potify|org\\.fooyin\\.fooyin|tidal-hifi)$";
            workspace = 9;
          }
          {
            name = "ws10-mail";
            match.class = "^([Tt]hunderbird|org\\.mozilla\\.thunderbird|net\\.thunderbird\\.Thunderbird|eu\\.betterbird\\.Betterbird)$";
            workspace = 10;
          }
          {
            name = "bitwarden-float";
            match.title = "(?i).*bitwarden password manager.*";
            float = true;
            center = true;
            pin = true;
          }
          {
            name = "notification-toasts-nofocus";
            match.title = "(?i)^notificationtoasts";
            no_focus = true;
          }
          {
            name = "xdg-portal-gtk-float";
            match.class = "^Xdg-desktop-portal-gtk$";
            float = true;
          }
          {
            name = "keepassxc-float";
            match = {
              class = "^(org\\.keepassxc\\.KeePassXC|KeePassXC)$";
              title = "^(Generate Password|(?i).*browser access request.*)$";
            };
            float = true;
          }
        ];
      };
    };

    services.hypridle = {
      enable = true;
      settings = {
        general = {
          lock_cmd = "pidof hyprlock || ${hyprlockBin}";
          before_sleep_cmd = "loginctl lock-session";
          after_sleep_cmd = "hyprctl dispatch dpms on";
        };
        listener = [
          {
            timeout = 600;
            on-timeout = "loginctl lock-session";
          }
          {
            timeout = 1200;
            on-timeout = "hyprctl dispatch dpms off";
            on-resume = "hyprctl dispatch dpms on";
          }
        ];
      };
    };

    programs.hyprlock.enable = true;
  };
}
