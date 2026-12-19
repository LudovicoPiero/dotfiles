{
  pkgs,
  lib,
  theme,
  menu,
  wlCopy,
  stash,
  hyprlockBin,
}:
let
  grimBin = lib.getExe pkgs.grim;
  slurpBin = lib.getExe pkgs.slurp;
  hyprshutdownBin = lib.getExe pkgs.hyprshutdown;
  clipboard = pkgs.writeShellScript "clipboard" ''
    set -euo pipefail
    id="$(${stash} list --format tsv | ${menu} --dmenu --only-match --accept-nth=1)" || exit 0
    [[ -n "$id" ]] || exit 0
    ${stash} decode "$id" | ${wlCopy}
  '';

  screenshot = pkgs.writeShellScript "screenshot" ''
    set -euo pipefail
    options=()
    if [[ "$1" != screen ]]; then
      geometry="$(${slurpBin} -b '${theme.colors.crust}99' -c '${theme.colors.mauve}ff')" || exit 0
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

  powerMenu = pkgs.writeShellScript "power-menu" ''
    choice=$(printf '%s\n' Lock Logout Reboot Shutdown | ${menu} --dmenu) || exit 0
    case "$choice" in
      Lock) exec ${hyprlockBin} ;;
      Logout) exec ${hyprshutdownBin} ;;
      Reboot) exec ${pkgs.systemd}/bin/systemctl reboot ;;
      Shutdown) exec ${pkgs.systemd}/bin/systemctl poweroff ;;
    esac
  '';
in
{
  inherit clipboard screenshot powerMenu;
}
