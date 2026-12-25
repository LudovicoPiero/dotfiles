{ config, pkgs, ... }:

{
  hm = { config, ... }: {

    home.sessionVariables = {
      GNUPGHOME = "${config.home.homeDirectory}/.config/gnupg";
    };

    programs.gpg = {
      enable = true;
      homedir = "${config.home.homeDirectory}/.config/gnupg";

      settings = {
        cert-digest-algo = "SHA512";
        charset = "utf-8";
        default-preference-list = "SHA512 SHA384 SHA256 AES256 AES192 AES ZLIB BZIP2 ZIP Uncompressed";
        fixed-list-mode = true;
        keyid-format = "0xlong";
        list-options = "show-uid-validity";
        no-comments = true;
        no-emit-version = true;
        no-symkey-cache = true;
        personal-cipher-preferences = "AES256 AES192 AES";
        personal-compress-preferences = "ZLIB BZIP2 ZIP Uncompressed";
        personal-digest-preferences = "SHA512 SHA384 SHA256";
        require-cross-certification = true;
        s2k-cipher-algo = "AES256";
        s2k-digest-algo = "SHA512";
        use-agent = true;
        verify-options = "show-uid-validity";
        with-fingerprint = true;
      };
    };

    services.gpg-agent = {
      enable = true;
      enableSshSupport = false;
      defaultCacheTtl = 3600;
      maxCacheTtl = 3600;
      grabKeyboardAndMouse = true;
      enableExtraSocket = true;
      pinentry.package = pkgs.pinentry-curses;
      extraConfig = ''
        allow-emacs-pinentry
        allow-loopback-pinentry
        allow-preset-passphrase
      '';
    };
  };
}
