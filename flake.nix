{
  inputs = {
    nixpkgs = {
      type = "github";
      owner = "NixOS";
      repo = "nixpkgs";
      ref = "nixos-unstable";
    };
    home-manager = {
      type = "github";
      owner = "nix-community";
      repo = "home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    basix = {
      url = "github:NotAShelf/basix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    hyprland = {
      type = "github";
      owner = "hyprwm";
      repo = "hyprland";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    firefox-addons = {
      type = "gitlab";
      owner = "rycee";
      repo = "nur-expressions";
      dir = "pkgs/firefox-addons";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    mnw.url = "github:Gerg-L/mnw";

    nib = {
      url = "github:manic-systems/nib";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    beer = {
      url = "git+https://git.notashelf.dev/notashelf/beer";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-index-database.url = "github:nix-community/nix-index-database";
    nix-index-database.inputs.nixpkgs.follows = "nixpkgs";
    chaotic = {
      url = "github:chaotic-cx/nyx/nyxpkgs-unstable";
      inputs.home-manager.follows = "home-manager";
    };
  };

  outputs =
    inputs@{
      nixpkgs,
      ...
    }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfree = true;
      };
    in
    {
      formatter.${system} = pkgs.nixfmt-tree;
      checks.${system} = import ./checks {
        inherit pkgs;
        src = inputs.self.outPath;
        home = inputs.self.nixosConfigurations.nixosbtw.config.home-manager.users.vo;
        neovim = inputs.self.nixosConfigurations.nixosbtw.config.programs.mnw.finalPackage;
      };
      packages.${system} = import ./packages { inherit (pkgs) callPackage; };
      nixosConfigurations = import ./hosts/default.nix inputs;
    };

}
