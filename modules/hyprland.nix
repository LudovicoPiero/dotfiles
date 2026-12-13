{
  lib,
  pkgs,
  inputs,
  ...
}:
let
  lua = lib.generators.mkLuaInline;

  hyprlandPackage = inputs.hyprland.packages.${pkgs.stdenv.hostPlatform.system}.default;
  hyprlandPortalPackage =
    inputs.hyprland.packages.${pkgs.stdenv.hostPlatform.system}.xdg-desktop-portal-hyprland;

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
        terminal = {
          _var = terminal;
        };
        fileManager = {
          _var = fileManager;
        };
        menu = {
          _var = menu;
        };
        mainMod = {
          _var = "SUPER";
        };

        monitor = {
          output = "eDP-1";
          mode = "2560x1440@165";
          position = "0x0";
          scale = "1";
        };

        env = [
          {
            _args = [
              "AQ_DRM_DEVICES"
              "/dev/dri/by-path/pci-0000:00:02.0-card:/dev/dri/by-path/pci-0000:01:00.0-card"
            ];
          }
          {
            _args = [
              "XCURSOR_SIZE"
              "24"
            ];
          }
          {
            _args = [
              "HYPRCURSOR_THEME"
              "rose-pine-hyprcursor"
            ];
          }
          {
            _args = [
              "HYPRCURSOR_SIZE"
              "24"
            ];
          }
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
          {
            _args = [
              "easeOutQuint"
              {
                type = "bezier";
                points = [
                  [
                    0.23
                    1
                  ]
                  [
                    0.32
                    1
                  ]
                ];
              }
            ];
          }
          {
            _args = [
              "almostLinear"
              {
                type = "bezier";
                points = [
                  [
                    0.5
                    0.5
                  ]
                  [
                    0.75
                    1
                  ]
                ];
              }
            ];
          }
          {
            _args = [
              "quick"
              {
                type = "bezier";
                points = [
                  [
                    0.15
                    0
                  ]
                  [
                    0.1
                    1
                  ]
                ];
              }
            ];
          }
        ];

        animation = [
          {
            leaf = "global";
            enabled = true;
            speed = 10;
            bezier = "default";
          }
          {
            leaf = "border";
            enabled = true;
            speed = 5.39;
            bezier = "easeOutQuint";
          }
          {
            leaf = "windows";
            enabled = true;
            speed = 4.79;
            bezier = "easeOutQuint";
          }
          {
            leaf = "windowsIn";
            enabled = true;
            speed = 4.1;
            bezier = "easeOutQuint";
            style = "popin 87%";
          }
          {
            leaf = "windowsOut";
            enabled = true;
            speed = 1.49;
            bezier = "quick";
            style = "popin 87%";
          }
          {
            leaf = "fade";
            enabled = true;
            speed = 3.03;
            bezier = "quick";
          }
          {
            leaf = "workspaces";
            enabled = true;
            speed = 1.94;
            bezier = "almostLinear";
            style = "fade";
          }
        ];

        gesture = {
          fingers = 3;
          direction = "horizontal";
          action = "workspace";
        };

        bind = [
          {
            _args = [
              (lua ''mainMod .. " + Return"'')
              (lua "hl.dsp.exec_cmd(terminal)")
            ];
          }
          {
            _args = [
              (lua ''mainMod .. " + E"'')
              (lua "hl.dsp.exec_cmd(fileManager)")
            ];
          }
          {
            _args = [
              (lua ''mainMod .. " + P"'')
              (lua "hl.dsp.exec_cmd(menu)")
            ];
          }
          {
            _args = [
              (lua ''mainMod .. " + SHIFT + P"'')
              (lua ''hl.dsp.exec_cmd("${cliphistBin} list | ${menu} --dmenu | ${cliphistBin} decode | ${wlCopy}")'')
            ];
          }
          {
            _args = [
              (lua ''mainMod .. " + W"'')
              (lua "hl.dsp.window.close()")
            ];
          }
          {
            _args = [
              (lua ''mainMod .. " + F"'')
              (lua "hl.dsp.window.fullscreen(0)")
            ];
          }
          {
            _args = [
              (lua ''mainMod .. " + space"'')
              (lua ''hl.dsp.window.float({ action = "toggle" })'')
            ];
          }
          {
            _args = [
              (lua ''mainMod .. " + V"'')
              (lua ''hl.dsp.layout("togglesplit")'')
            ];
          }
          {
            _args = [
              (lua ''mainMod .. " + S"'')
              (lua "hl.dsp.window.pseudo()")
            ];
          }
          {
            _args = [
              (lua ''mainMod .. " + SHIFT + C"'')
              (lua ''hl.dsp.exec_cmd("hyprctl reload")'')
            ];
          }
          {
            _args = [
              (lua ''mainMod .. " + SHIFT + E"'')
              (lua ''hl.dsp.exec_cmd("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'")'')
            ];
          }
          {
            _args = [
              (lua ''mainMod .. " + X"'')
              (lua ''hl.dsp.exec_cmd("printf 'Lock\\nLogout\\nReboot\\nShutdown' | ${menu} --dmenu | xargs -I{} sh -c 'case \"{}\" in Lock) ${hyprlockBin};; Logout) ${hyprshutdownBin};; Reboot) systemctl reboot;; Shutdown) systemctl poweroff;; esac'")'')
            ];
          }
          {
            _args = [
              "Print"
              (lua ''hl.dsp.exec_cmd('${grimBin} -g "$(${slurpBin})" - | ${wlCopy} -t image/png')'')
            ];
          }

          {
            _args = [
              (lua ''mainMod .. " + h"'')
              (lua ''hl.dsp.focus({ direction = "left" })'')
            ];
          }
          {
            _args = [
              (lua ''mainMod .. " + j"'')
              (lua ''hl.dsp.focus({ direction = "down" })'')
            ];
          }
          {
            _args = [
              (lua ''mainMod .. " + k"'')
              (lua ''hl.dsp.focus({ direction = "up" })'')
            ];
          }
          {
            _args = [
              (lua ''mainMod .. " + l"'')
              (lua ''hl.dsp.focus({ direction = "right" })'')
            ];
          }
          {
            _args = [
              (lua ''mainMod .. " + Left"'')
              (lua ''hl.dsp.focus({ direction = "left" })'')
            ];
          }
          {
            _args = [
              (lua ''mainMod .. " + Down"'')
              (lua ''hl.dsp.focus({ direction = "down" })'')
            ];
          }
          {
            _args = [
              (lua ''mainMod .. " + Up"'')
              (lua ''hl.dsp.focus({ direction = "up" })'')
            ];
          }
          {
            _args = [
              (lua ''mainMod .. " + Right"'')
              (lua ''hl.dsp.focus({ direction = "right" })'')
            ];
          }

          {
            _args = [
              (lua ''mainMod .. " + SHIFT + h"'')
              (lua ''hl.dsp.window.swap({ direction = "left" })'')
            ];
          }
          {
            _args = [
              (lua ''mainMod .. " + SHIFT + j"'')
              (lua ''hl.dsp.window.swap({ direction = "down" })'')
            ];
          }
          {
            _args = [
              (lua ''mainMod .. " + SHIFT + k"'')
              (lua ''hl.dsp.window.swap({ direction = "up" })'')
            ];
          }
          {
            _args = [
              (lua ''mainMod .. " + SHIFT + l"'')
              (lua ''hl.dsp.window.swap({ direction = "right" })'')
            ];
          }
          {
            _args = [
              (lua ''mainMod .. " + SHIFT + Left"'')
              (lua ''hl.dsp.window.swap({ direction = "left" })'')
            ];
          }
          {
            _args = [
              (lua ''mainMod .. " + SHIFT + Down"'')
              (lua ''hl.dsp.window.swap({ direction = "down" })'')
            ];
          }
          {
            _args = [
              (lua ''mainMod .. " + SHIFT + Up"'')
              (lua ''hl.dsp.window.swap({ direction = "up" })'')
            ];
          }
          {
            _args = [
              (lua ''mainMod .. " + SHIFT + Right"'')
              (lua ''hl.dsp.window.swap({ direction = "right" })'')
            ];
          }

          {
            _args = [
              (lua ''mainMod .. " + Q"'')
              (lua ''hl.dsp.workspace.toggle_special("magic")'')
            ];
          }
          {
            _args = [
              (lua ''mainMod .. " + SHIFT + Q"'')
              (lua ''hl.dsp.window.move({ workspace = "special:magic" })'')
            ];
          }
          {
            _args = [
              (lua ''mainMod .. " + minus"'')
              (lua ''hl.dsp.workspace.toggle_special("magic")'')
            ];
          }
          {
            _args = [
              (lua ''mainMod .. " + SHIFT + minus"'')
              (lua ''hl.dsp.window.move({ workspace = "special:magic" })'')
            ];
          }

          {
            _args = [
              (lua ''mainMod .. " + mouse_down"'')
              (lua ''hl.dsp.focus({ workspace = "e+1" })'')
            ];
          }
          {
            _args = [
              (lua ''mainMod .. " + mouse_up"'')
              (lua ''hl.dsp.focus({ workspace = "e-1" })'')
            ];
          }

          {
            _args = [
              (lua ''mainMod .. " + mouse:272"'')
              (lua "hl.dsp.window.drag()")
              { mouse = true; }
            ];
          }
          {
            _args = [
              (lua ''mainMod .. " + mouse:273"'')
              (lua "hl.dsp.window.resize()")
              { mouse = true; }
            ];
          }

          {
            _args = [
              (lua ''mainMod .. " + R"'')
              (lua ''hl.dsp.submap("resize")'')
            ];
          }

          {
            _args = [
              "XF86AudioRaiseVolume"
              (lua ''hl.dsp.exec_cmd("wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%+")'')
              {
                locked = true;
                repeating = true;
              }
            ];
          }
          {
            _args = [
              "XF86AudioLowerVolume"
              (lua ''hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-")'')
              {
                locked = true;
                repeating = true;
              }
            ];
          }
          {
            _args = [
              "XF86AudioMute"
              (lua ''hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle")'')
              {
                locked = true;
                repeating = true;
              }
            ];
          }
          {
            _args = [
              "XF86AudioMicMute"
              (lua ''hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle")'')
              {
                locked = true;
                repeating = true;
              }
            ];
          }
          {
            _args = [
              "XF86MonBrightnessUp"
              (lua ''hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+")'')
              {
                locked = true;
                repeating = true;
              }
            ];
          }
          {
            _args = [
              "XF86MonBrightnessDown"
              (lua ''hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-")'')
              {
                locked = true;
                repeating = true;
              }
            ];
          }

          {
            _args = [
              "XF86AudioNext"
              (lua ''hl.dsp.exec_cmd("playerctl next")'')
              { locked = true; }
            ];
          }
          {
            _args = [
              "XF86AudioPause"
              (lua ''hl.dsp.exec_cmd("playerctl play-pause")'')
              { locked = true; }
            ];
          }
          {
            _args = [
              "XF86AudioPlay"
              (lua ''hl.dsp.exec_cmd("playerctl play-pause")'')
              { locked = true; }
            ];
          }
          {
            _args = [
              "XF86AudioPrev"
              (lua ''hl.dsp.exec_cmd("playerctl previous")'')
              { locked = true; }
            ];
          }
        ]
        ++ lib.concatMap (
          i:
          let
            key = toString (lib.mod i 10);
            ws = toString i;
          in
          [
            {
              _args = [
                (lua ''mainMod .. " + ${key}"'')
                (lua "hl.dsp.focus({ workspace = ${ws} })")
              ];
            }
            {
              _args = [
                (lua ''mainMod .. " + SHIFT + ${key}"'')
                (lua "hl.dsp.window.move({ workspace = ${ws} })")
              ];
            }
          ]
        ) (lib.range 1 10);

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
