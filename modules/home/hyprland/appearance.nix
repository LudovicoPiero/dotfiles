{ hex }:
{
  general = {
    gaps_in = 2;
    gaps_out = 2;
    border_size = 2;
    col = {
      active_border = {
        colors = [
          "rgba(${hex.accent}ee)"
          "rgba(${hex.accent2}ee)"
        ];
        angle = 45;
      };
      inactive_border = "rgba(${hex.surface1}aa)";
    };
    resize_on_border = false;
    allow_tearing = false;
    layout = "dwindle";
  };

  decoration = {
    rounding = 0;
    active_opacity = 1.0;
    inactive_opacity = 1.0;
    shadow = {
      enabled = false;
      color = "rgba(${hex.crust}ee)";
    };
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
}
