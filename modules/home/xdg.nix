{ pkgs, ... }:

{
  hm =
    { config, ... }:
    let
      browser = [ "firefox.desktop" ];
      thunderbirdDesktop = [ "thunderbird.desktop" ];
      associations = {
        "application/x-extension-htm" = browser;
        "application/x-extension-html" = browser;
        "application/x-extension-shtml" = browser;
        "application/x-extension-xht" = browser;
        "application/x-extension-xhtml" = browser;
        "application/xhtml+xml" = browser;
        "text/html" = browser;
        "x-scheme-handler/about" = browser;
        "x-scheme-handler/ftp" = browser;
        "x-scheme-handler/http" = browser;
        "x-scheme-handler/https" = browser;
        "x-scheme-handler/unknown" = browser;
        "inode/directory" = [ "thunar.desktop" ];

        "audio/*" = [ "mpv.desktop" ];
        "video/*" = [ "mpv.desktop" ];
        "image/*" = [ "imv.desktop" ];
        "application/json" = browser;
        "application/pdf" = [ "org.pwmt.zathura.desktop" ];
        "x-scheme-handler/discord" = [ "com.discord.libdiscord.desktop" ];
        "x-scheme-handler/tg" = [ "org.telegram.desktop.desktop" ];
        "x-scheme-handler/mailto" = thunderbirdDesktop;
        "message/rfc822" = thunderbirdDesktop;
        "x-scheme-handler/mid" = thunderbirdDesktop;
      };
    in
    {
      home.packages = with pkgs; [
        imv
        mpv
        telegram-desktop
        thunderbird
        zathura
      ];

      xdg = {
        enable = true;
        cacheHome = "${config.home.homeDirectory}/.cache";

        mimeApps = {
          enable = true;
          defaultApplications = associations;
        };

        userDirs = {
          enable = true;
          createDirectories = true;
          documents = "${config.home.homeDirectory}/Documents";
          download = "${config.home.homeDirectory}/Downloads";
          music = "${config.home.homeDirectory}/Music";
          pictures = "${config.home.homeDirectory}/Pictures";
          videos = "${config.home.homeDirectory}/Videos";
          desktop = config.home.homeDirectory;
          extraConfig = {
            XDG_CODE_DIR = "${config.home.homeDirectory}/Code";
            XDG_GAMES_DIR = "${config.home.homeDirectory}/Games";
            XDG_SCREENSHOT_DIR = "${config.xdg.userDirs.pictures}/Screenshots";
            XDG_RECORD_DIR = "${config.xdg.userDirs.videos}/Record";
          };
        };
      };
    };
}
