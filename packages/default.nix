{
  callPackage,
  lib,
  stdenv,
}:
let
  entries = builtins.readDir ./.;
  packageDirs = builtins.filter (
    name: entries.${name} == "directory" && builtins.pathExists (./. + "/${name}/default.nix")
  ) (builtins.attrNames entries);
  allPackages = builtins.listToAttrs (
    map (name: {
      inherit name;
      value = callPackage (./. + "/${name}") { };
    }) packageDirs
  );
in
lib.filterAttrs (_: pkg: lib.meta.availableOn stdenv.hostPlatform pkg) allPackages
