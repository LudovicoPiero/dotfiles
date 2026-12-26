{
  inputs,
  pkgs,
  ...
}:
{
  imports = [
    ./theme.nix
    ./init.nix
    ./aliases.nix
    ./functions.nix
  ];

  programs.fish.enable = true;
  programs.command-not-found.enable = false;
  users.users.vo.shell = pkgs.fish;

  hm = {
    imports = [
      inputs.nix-index-database.homeModules.default
    ];

    programs = {
      fish.enable = true;

      nix-index-database.comma.enable = true;
      nix-index = {
        enable = true;
        enableFishIntegration = true;
        package = inputs.nix-index-database.packages.${pkgs.stdenv.hostPlatform.system}.nix-index-with-db;
      };

      zoxide.enable = true;

      direnv = {
        enable = true;
        nix-direnv.enable = true;
      };
    };
  };
}
