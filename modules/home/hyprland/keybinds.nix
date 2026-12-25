{
  pkgs,
  lib,
  theme,
  menu,
  wlCopy,
  hyprlockBin,
  hyprshutdownBin,
  stash,
  args,
  lua,
}:
let
  inherit
    (import ./scripts.nix {
      inherit
        pkgs
        lib
        theme
        menu
        wlCopy
        stash
        hyprlockBin
        hyprshutdownBin
        ;
    })
    screenshot
    clipboard
    powerMenu
    ;
  media = lib.getExe (import ../media.nix { inherit pkgs; });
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
  singleBind = mediaBind { };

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
  bind = [

    # Launchers and clipboard
    (bind "Return" "exec_cmd(terminal)")
    (bind "E" "exec_cmd(fileManager)")
    (bind "P" "exec_cmd(menu)")
    (bind "SHIFT + P" ''exec_cmd("${clipboard}")'')

    # Window management
    (bind "W" "window.close()")
    (bind "F" "window.fullscreen(0)")
    (bind "space" ''window.float({ action = "toggle" })'')
    (bind "V" ''layout("togglesplit")'')
    (bind "S" "window.pseudo()")

    # Session
    (bind "SHIFT + C" ''exec_cmd("hyprctl reload")'')
    (bind "SHIFT + E" ''exec_cmd("${hyprshutdownBin}")'')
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
    (repeatBind "XF86AudioRaiseVolume" "${media} louder")
    (repeatBind "XF86AudioLowerVolume" "${media} quieter")
    (singleBind "XF86AudioMute" "${media} mute")
    (singleBind "XF86AudioMicMute" "${media} mic")
    (repeatBind "XF86MonBrightnessUp" "${media} brighter")
    (repeatBind "XF86MonBrightnessDown" "${media} dimmer")

    # Playback
    (singleBind "XF86AudioNext" "${lib.getExe pkgs.playerctl} next")
    (singleBind "XF86AudioPause" "${lib.getExe pkgs.playerctl} play-pause")
    (singleBind "XF86AudioPlay" "${lib.getExe pkgs.playerctl} play-pause")
    (singleBind "XF86AudioPrev" "${lib.getExe pkgs.playerctl} previous")

    # Laptop fallback playback (no media keys)
    (singleBind (super "ALT + space") "${lib.getExe pkgs.playerctl} play-pause")
    (singleBind (super "ALT + Left") "${lib.getExe pkgs.playerctl} previous")
    (singleBind (super "ALT + Right") "${lib.getExe pkgs.playerctl} next")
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

}
