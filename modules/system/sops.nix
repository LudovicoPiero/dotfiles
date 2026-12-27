{
  config,
  lib,
  pkgs,
  hostname ? config.networking.hostName,
  ...
}:
let
  cfg = config.my.sops;
in
{
  options.my.sops = {
    enable = lib.mkEnableOption "sops-nix secret management";

    defaultSopsFile = lib.mkOption {
      type = lib.types.path;
      default = ../../secrets/secrets.yaml;
      description = ''
        Default SOPS encrypted secrets file. Override per-host (for example,
        `../../secrets/${hostname}.yaml`) when using host-scoped secret files.
      '';
    };

    manageUserPasswords = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = ''
        When `my.sops.enable` is true, manage `vo` and `root` hashed passwords
        via sops secrets (`userPassword` and `rootPassword`) with
        `neededForUsers = true`.
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    sops = {
      defaultSopsFile = cfg.defaultSopsFile;
      age = {
        sshKeyPaths = lib.mkDefault [ "/etc/ssh/ssh_host_ed25519_key" ];
        keyFile = lib.mkDefault "/var/lib/sops-nix/key.txt";
        generateKey = lib.mkDefault true;
      };
      secrets = lib.mkIf cfg.manageUserPasswords {
        userPassword.neededForUsers = true;
        rootPassword.neededForUsers = true;
      };
    };

    environment.systemPackages = with pkgs; [
      age
      sops
      ssh-to-age
    ];
  };
}
