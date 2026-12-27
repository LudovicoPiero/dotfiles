{
  lib,
  pkgs,
  config,
  theme,
  inputs,
  ...
}:
let
  lua = lib.generators.mkLuaInline;

  terminal = lib.getExe inputs.beer.packages.${pkgs.stdenv.hostPlatform.system}.beer;
  fileManager = lib.getExe pkgs.thunar;
  menu = lib.getExe pkgs.fuzzel;
  wlCopy = lib.getExe' pkgs.wl-clipboard "wl-copy";
  hyprlockBin = lib.getExe pkgs.hyprlock;
  hyprshutdownBin = lib.getExe pkgs.hyprshutdown;
  makoBin = lib.getExe pkgs.mako;
  swaybgBin = lib.getExe pkgs.swaybg;
  waybarBin = lib.getExe pkgs.waybar;
  thunderbirdBin = lib.getExe config.hm.programs.thunderbird.finalPackage;
  # Home Manager represents positional Lua arguments with _args.
  args = first: second: {
    _args = [
      first
      second
    ];
  };
in
{
  services.stash-clipboard.enable = true;

  hm = import ./idle.nix { inherit hyprlockBin theme; } // {
    services.hyprpolkitagent.enable = true;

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
            theme
            menu
            wlCopy
            hyprlockBin
            hyprshutdownBin
            args
            lua
            ;
          stash = lib.getExe config.services.stash-clipboard.package;
        }
        // {
          window_rule = import ./window-rules.nix;
          terminal._var = terminal;
          fileManager._var = fileManager;
          menu._var = menu;
          mainMod._var = "SUPER";

          on = {
            _args = [
              "hyprland.start"
              (lua ''
                function()
                  hl.exec_cmd("gnome-keyring-daemon --start --components=secrets")
                  hl.exec_cmd("${thunderbirdBin}", { workspace = "10 silent" })
                  hl.exec_cmd("${makoBin}")
                  hl.exec_cmd("${waybarBin}")
                  hl.exec_cmd("${config.i18n.inputMethod.package}/bin/fcitx5 -d")
                  hl.exec_cmd("${swaybgBin} -i ${../../../assets/wallpaper.png} -m fill")
                end
              '')
            ];
          };

          config = [
            (
              import ./appearance.nix { inherit (theme) hex; }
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

      extraConfig = ''
        local theme_file = (os.getenv("XDG_CONFIG_HOME") or (os.getenv("HOME") .. "/.config")) .. "/themes/current/hyprland.lua"
        local load_theme = loadfile(theme_file)
        if load_theme then
          pcall(load_theme)
        end
      '';
    };
  };
}
