{ ... }:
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
        interface = "^(wl|wlan).*";
        format-wifi = "{essid}";
        format-disconnected = "";
        tooltip = false;
      };

      "network#ethernet" = {
        interface = "^(en|eth).*";
        format-ethernet = "eth";
        format-disconnected = "";
        tooltip = false;
      };

      battery = {
        format = "{capacity}%";
        format-charging = "{capacity}%+";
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
        background: #222222;
        color: #eeeeee;
      }

      #workspaces button {
        padding: 0 8px;
        color: #eeeeee;
        background: transparent;
      }

      #workspaces button.active {
        background: #555555;
      }

      #battery,
      #custom-ipv6,
      #network,
      #custom-home,
      #cpu,
      #memory,
      #tray
      #clock {
        padding: 0 8px;
      }
    '';
  };
}
