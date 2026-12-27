{
  config,
  lib,
  ...
}:
let
  useSopsPasswords = config.my.sops.enable && config.my.sops.manageUserPasswords;
in
{
  users.mutableUsers = lib.mkDefault false;

  users.users = {
    vo = {
      isNormalUser = true;
      extraGroups = [
        "wheel"
      ];
      hashedPasswordFile = lib.mkDefault (
        if useSopsPasswords then config.sops.secrets.userPassword.path else "/persist/secrets/vo-password"
      );
    };

    root.hashedPasswordFile = lib.mkDefault (
      if useSopsPasswords then config.sops.secrets.rootPassword.path else "/persist/secrets/root-password"
    );
  };
}
