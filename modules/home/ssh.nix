_: {
  programs.ssh.startAgent = true;
  services.gnome.gcr-ssh-agent.enable = false;

  hm = { config, ... }: {
    programs.ssh = {
      enable = true;
      matchBlocks."*" = {
        addKeysToAgent = "yes";
        identityFile = "${config.home.homeDirectory}/.ssh/id_ed25519";
      };
    };
  };
}
