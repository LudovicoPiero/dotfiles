{
  # Base NixOS system layer shared by all hosts.
  # Desktop/server profiles (`./system/profiles/*`) and Home Manager entrypoints
  # (`./home`, `./home/base.nix`, `./home/desktop.nix`) are composed per host via
  # `mkHost` in `hosts/default.nix`.
  imports = [
    ./system
  ];
}
