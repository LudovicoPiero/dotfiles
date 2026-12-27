inputs@{
  nixpkgs,
  home-manager,
  sops-nix,
  chaotic,
  ...
}:
let
  inherit (nixpkgs) lib;

  homeProfiles = {
    desktop = ../modules/home;
    server = ../modules/home/base.nix;
  };

  mkHost =
    {
      hostname,
      system ? "x86_64-linux",
      extraModules ? [ ],
      homeProfile ? null, # "desktop", "server", or null
    }:
    let
      useHomeManager = homeProfile != null;
      homeModule =
        if useHomeManager then
          homeProfiles.${homeProfile} or (throw "Unknown homeProfile '${homeProfile}' for host '${hostname}'")
        else
          null;
    in
    lib.nixosSystem {
      inherit system;
      specialArgs = {
        inherit inputs hostname;
      };
      modules = [
        ./${hostname}
        ../modules/system
        sops-nix.nixosModules.sops
        { networking.hostName = lib.mkDefault hostname; }
      ]
      ++ lib.optionals useHomeManager [
        home-manager.nixosModules.home-manager
        (lib.mkAliasOptionModule [ "hm" ] [ "home-manager" "users" "vo" ])
        homeModule
        {
          home-manager = {
            extraSpecialArgs = { inherit inputs hostname; };
            useGlobalPkgs = true;
            useUserPackages = true;
            backupFileExtension = "bak";
          };
        }
      ]
      ++ extraModules;
    };
in
{
  nixosbtw = mkHost {
    hostname = "nixosbtw";
    system = "x86_64-linux";
    homeProfile = "desktop";
    extraModules = [
      chaotic.nixosModules.default
      ../modules/system/profiles/desktop.nix
    ];
  };

  # Example future headless cloud server host:
  # server = mkHost {
  #   hostname = "server";
  #   system = "aarch64-linux"; # or "x86_64-linux"
  #   homeProfile = "server"; # or null to skip Home Manager
  #   extraModules = [
  #     ../modules/system/profiles/server.nix
  #   ];
  # };
}
