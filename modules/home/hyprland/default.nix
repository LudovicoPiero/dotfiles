{
  lib,
  pkgs,
  config,
  ...
}:
let
  lua = lib.generators.mkLuaInline;

  terminal = lib.getExe pkgs.ghostty;
  fileManager = lib.getExe pkgs.thunar;
  menu = lib.getExe pkgs.fuzzel;
  cliphistBin = lib.getExe pkgs.cliphist;
  wlCopy = lib.getExe' pkgs.wl-clipboard "wl-copy";
  wlPaste = lib.getExe' pkgs.wl-clipboard "wl-paste";
  hyprlockBin = lib.getExe pkgs.hyprlock;
  makoBin = lib.getExe pkgs.mako;
  swaybgBin = lib.getExe pkgs.swaybg;
  waybarBin = lib.getExe pkgs.waybar;
  # Home Manager represents positional Lua arguments with _args.
  args = first: second: {
    _args = [
      first
      second
    ];
  };
in
{
  hm = import ./idle.nix { inherit hyprlockBin; } // {
    home.packages = with pkgs; [
      cliphist
      rose-pine-hyprcursor
    ];

    wayland.windowManager.hyprland = {
      enable = true;
      configType = "lua";
      package = config.programs.hyprland.package;
      portalPackage = config.programs.hyprland.portalPackage;
      systemd.enable = !config.programs.hyprland.withUWSM;

      settings =
        import ./animations.nix { inherit args; }
        // import ./keybinds.nix {
          inherit
            pkgs
            lib
            menu
            wlCopy
            hyprlockBin
            cliphistBin
            args
            lua
            ;
        }
        // {
          window_rule = import ./window-rules.nix;
          terminal._var = terminal;
          fileManager._var = fileManager;
          menu._var = menu;
          mainMod._var = "SUPER";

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
                  hl.exec_cmd("${config.i18n.inputMethod.package}/bin/fcitx5 -d")
                  hl.exec_cmd("${swaybgBin} -i ${../../../assets/wallpaper.png} -m fill")
                  hl.exec_cmd("${wlPaste} --type text --watch ${cliphistBin} store")
                  hl.exec_cmd("${wlPaste} --type image --watch ${cliphistBin} store")
                end
              '')
            ];
          };

          config = [
            (
              import ./appearance.nix
              // {
                input = {
                  kb_layout = config.services.xserver.xkb.layout;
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
            )
          ];

          gesture = {
            fingers = 3;
            direction = "horizontal";
            action = "workspace";
          };
        };
    };
  };
}
