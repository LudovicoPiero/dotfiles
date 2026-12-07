inputs@{
  nixpkgs,
  home-manager,
  ...
}:
{
  nixosConfigurations.nixosbtw = nixpkgs.lib.nixosSystem {
    system = "x86_64-linux";
    specialArgs = {
      inherit inputs;
    };
    modules = [
      ./nixosbtw
      home-manager.nixosModules.home-manager
      {
        home-manager = {
          useGlobalPkgs = true;
          useUserPackages = true;
          backupFileExtension = "bak";
        };
      }
    ];
  };
}
