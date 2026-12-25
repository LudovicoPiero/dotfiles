{ pkgs, ... }:

{
  programs.steam = {
    enable = true;
    gamescopeSession.enable = true;
    extraPackages = [ pkgs.mangohud ];
    extraCompatPackages = [
      pkgs.proton-ge-bin
      (pkgs.dwproton-bin.overrideAttrs (
        finalAttrs: _: {
          version = "dwproton-11.0-20";
          src = pkgs.fetchzip {
            url = "https://dawn.wine/dawn-winery/dwproton/releases/download/${finalAttrs.version}/${finalAttrs.toolName}.tar.xz";
            hash = "sha256-1sQ7ryXJ+7YfltXP+0KNEINiMYvI58O9V2sQHm2JLwg=";
          };
        }
      ))
    ];
  };

  programs.gamemode.enable = true;
  hardware.steam-hardware.enable = true;

  # Install a udev package instead of using services.udev.extraRules; see nixpkgs#308681.
  # Adapted from https://github.com/JManch/nixos/blob/e5b32acccd54334f2434562e715cc41422ac76a3/modules/nixos/hardware/8bitdo-ultimate-2.nix
  services.udev.packages = [
    (pkgs.writeTextFile {
      name = "8bitdo-ultimate-2-udev-rules";
      destination = "/etc/udev/rules.d/70-8bitdo-ultimate-2.rules";
      text = ''
        # XInput mode
        SUBSYSTEM=="hidraw", ATTRS{idProduct}=="310b", ATTRS{idVendor}=="2dc8", TAG+="uaccess"
        # DInput mode
        SUBSYSTEM=="hidraw", ATTRS{idProduct}=="6012", ATTRS{idVendor}=="2dc8", TAG+="uaccess"

        # Bootloader mode
        SUBSYSTEM=="hidraw", ATTRS{idProduct}=="3208", ATTRS{idVendor}=="2dc8", TAG+="uaccess"
        # Dongle mode
        SUBSYSTEM=="hidraw", ATTRS{idProduct}=="6013", ATTRS{idVendor}=="2dc8", TAG+="uaccess"
      '';
    })
  ];
}
