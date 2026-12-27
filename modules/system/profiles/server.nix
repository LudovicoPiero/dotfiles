{ lib, ... }:

{
  my.profiles.server.enable = lib.mkDefault true;

  # Hardened OpenSSH defaults for headless cloud hosts.
  # Add per-host authorized keys under `users.users.vo.openssh.authorizedKeys.keys`
  # (or manage host credentials declaratively via `my.sops.enable = true`).
  services.openssh = {
    enable = lib.mkDefault true;
    openFirewall = lib.mkDefault true;
    settings = {
      PermitRootLogin = lib.mkDefault "no";
      PasswordAuthentication = lib.mkDefault false;
      KbdInteractiveAuthentication = lib.mkDefault false;
      X11Forwarding = lib.mkDefault false;
    };
  };

  networking.firewall.enable = lib.mkDefault true;

  # Headless Nix defaults: avoid keeping build derivations/outputs on small server disks.
  nix.settings = {
    keep-derivations = lib.mkOverride 900 false;
    keep-outputs = lib.mkOverride 900 false;
  };

  documentation.nixos.enable = lib.mkDefault false;

  services.journald.settings.Journal = {
    SystemMaxUse = lib.mkDefault "500M";
    MaxRetentionSec = lib.mkDefault "1month";
  };

  systemd.oomd.enable = lib.mkDefault true;
  boot.tmp.cleanOnBoot = lib.mkDefault true;
}
