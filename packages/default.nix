{ callPackage }:
let
  entries = builtins.readDir ./.;
  packageDirs = builtins.filter (
    name: entries.${name} == "directory" && builtins.pathExists (./. + "/${name}/default.nix")
  ) (builtins.attrNames entries);
in
builtins.listToAttrs (
  map (name: {
    name = name;
    value = callPackage (./. + "/${name}") { };
  }) packageDirs
)
