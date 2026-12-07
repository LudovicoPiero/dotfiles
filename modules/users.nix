{
  users.mutableUsers = false;

  users.users = {
    vo = {
      isNormalUser = true;
      extraGroups = [
        "networkmanager"
        "wheel"
        "video"
        "input"
      ];
      hashedPasswordFile = "/persist/secrets/vo-password";
    };

    root.hashedPasswordFile = "/persist/secrets/root-password";
  };
}
