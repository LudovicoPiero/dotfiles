{
  pkgs,
  lib,
  theme,
  ...
}:
let
  inherit (theme) colors;
  media = lib.getExe (import ./media.nix { inherit pkgs; });
  notify = "${pkgs.libnotify}/bin/notify-send -a Battery";
in
{
  hm.programs.waybar = {
    enable = true;
    systemd.enable = false;

    settings.mainBar = {
      layer = "top";
      position = "bottom";
      height = 28;
      spacing = 0;

      modules-left = [ "hyprland/workspaces" ];
      modules-right = [
        "custom/ipv6"
        "network#wifi"
        "network#ethernet"
        "bluetooth"
        "wireplumber"
        "battery"
        "custom/home"
        "cpu"
        "memory"
        "clock"
        "tray"
      ];

      "hyprland/workspaces" = {
        disable-scroll = true;
        all-outputs = true;
        format = "{name}";
      };

      "custom/ipv6" = {
        exec = "ip -6 -o addr show scope global 2>/dev/null | awk '{print $4}' | cut -d/ -f1 | head -n1";
        format = "{}";
        interval = 30;
        tooltip = false;
      };

      "network#wifi" = {
        interface = "wl*";
        format-wifi = "{essid}";
        format-disconnected = "";
        tooltip = false;
      };

      "network#ethernet" = {
        interface = "en*";
        format-ethernet = "eth";
        format-disconnected = "";
        tooltip = false;
      };

      bluetooth = {
        format = "BT";
        format-off = "";
        format-disabled = "";
        format-connected = "BT {device_alias}";
        format-connected-battery = "BT {device_alias} {device_battery_percentage}%";
        tooltip-format-connected = "{device_enumerate}";
        tooltip-format-enumerate-connected = "{device_alias}";
        tooltip-format-enumerate-connected-battery = "{device_alias} {device_battery_percentage}%";
      };

      wireplumber = {
        format = "Vol {volume}%";
        format-muted = "Muted";
        on-click = "${media} mute";
        on-click-right = "${lib.getExe pkgs.pavucontrol}";
        on-scroll-up = "${media} louder";
        on-scroll-down = "${media} quieter";
      };

      battery = {
        states = {
          warning = 20;
          critical = 10;
        };
        events = {
          on-discharging-warning = "${notify} 'Battery low' '20% or less remaining'";
          on-discharging-critical = "${notify} -u critical 'Battery critical' '10% or less remaining'";
        };
        format = "{capacity}%";
        interval = 5;
        format-discharging = "{capacity}% {power:.1f} W";
        format-charging = "{capacity}%+ {power:.1f} W";
        format-full = "{capacity}%";
        tooltip = false;
      };

      "custom/home" = {
        exec = "df -h /home 2>/dev/null | awk 'NR==2 {print $3 \"/\" $2}'";
        format = "{}";
        interval = 300;
        tooltip = false;
      };

      cpu = {
        format = "{usage}%";
        tooltip = false;
      };

      memory = {
        format = "{used:0.1f}G/{total:0.1f}G";
        tooltip = false;
      };

      clock = {
        format = "{:%A, %d %B %Y %I:%M %p}";
        tooltip = false;
      };
    };

    style = ''
      * {
        border: none;
        border-radius: 0;
        min-height: 0;
        font-family: "Inter";
        font-size: 13px;
      }

      window#waybar {
        background: ${colors.base};
        color: ${colors.text};
      }

      #workspaces button {
        padding: 0 8px;
        color: ${colors.text};
        background: transparent;
      }

      #workspaces button:hover {
        background: ${colors.surface0};
      }

      #workspaces button.active {
        background: ${colors.mauve};
        color: ${colors.crust};
      }

      #workspaces button.urgent {
        background: ${colors.red};
        color: ${colors.crust};
      }

      #battery.charging { color: ${colors.green}; }
      #battery.discharging.warning { color: ${colors.yellow}; }
      #battery.discharging.critical { color: ${colors.red}; }
      #wireplumber.muted { color: ${colors.peach}; }

      #bluetooth,
      #wireplumber,
      #battery,
      #custom-ipv6,
      #network,
      #custom-home,
      #cpu,
      #memory,
      #tray,
      #clock {
        padding: 0 8px;
      }
    '';
  };
}
