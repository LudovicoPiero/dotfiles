inputs@{
  nixpkgs,
  home-manager,
  chaotic,
  ...
}:
{
  nixosbtw = nixpkgs.lib.nixosSystem {
    system = "x86_64-linux";
    specialArgs = {
      inherit inputs;
    };
    modules = [
      ./nixosbtw
      home-manager.nixosModules.home-manager
      chaotic.nixosModules.default
      {
        home-manager = {
          extraSpecialArgs = { inherit inputs; };
          useGlobalPkgs = true;
          useUserPackages = true;
          backupFileExtension = "bak";
        };
      }
    ];
  };
}
