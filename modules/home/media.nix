{ pkgs }:
pkgs.writeShellApplication {
  name = "desktop-media";
  runtimeInputs = with pkgs; [
    brightnessctl
    gawk
    libnotify
    wireplumber
  ];
  text = builtins.readFile ./media.sh;
}
