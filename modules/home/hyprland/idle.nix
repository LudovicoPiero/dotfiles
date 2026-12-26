{ hyprlockBin, theme }:
let
  inherit (theme) hex;
in
{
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

  programs.hyprlock = {
    enable = true;
    settings = {
      background.color = "rgb(${hex.base})";
      input-field = {
        inner_color = "rgb(${hex.mantle})";
        outer_color = "rgb(${hex.accent})";
        font_color = "rgb(${hex.text})";
        check_color = "rgb(${hex.green})";
        fail_color = "rgb(${hex.red})";
        capslock_color = "rgb(${hex.yellow})";
        fade_on_empty = false;
      };
    };
  };
}
