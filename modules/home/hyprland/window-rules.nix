[
  {
    name = "inhibit-idle-in-fullscreen";
    match.class = ".*";
    idle_inhibit = "fullscreen";
  }
  {
    name = "suppress-maximize-events";
    match.class = ".*";
    suppress_event = "maximize";
  }
  {
    name = "fix-xwayland-drags";
    match = {
      class = "^$";
      title = "^$";
      xwayland = true;
      float = true;
      fullscreen = false;
      pin = false;
    };
    no_focus = true;
  }
  {
    name = "youtube-fullscreen";
    match = {
      class = "^(Chromium-browser|Brave-browser|firefox|Firefox|zen|Zen|floorp|Floorp|Google-chrome|chrome)$";
      title = "(?i).*youtube.*";
    };
    fullscreen = true;
  }
  {
    name = "firefox-sharing-indicator";
    match = {
      class = "^firefox$";
      title = "^Firefox — Sharing Indicator$";
    };
    float = true;
  }
  {
    name = "ws1-jetbrains";
    match.class = "(?i)^jetbrains-";
    workspace = 1;
  }
  {
    name = "ws6-albion";
    match.class = "^(Albion Online Launcher|Albion-Online)$";
    workspace = 6;
  }
  {
    name = "ws6-steam";
    match.class = "(?i)^Steam$";
    workspace = 6;
  }
  {
    name = "ws6-steam-signin";
    match.title = "^Sign in to Steam$";
    workspace = 6;
  }
  {
    name = "steam-popups-float";
    match = {
      class = "^Steam$";
      title = "^(Friends|Steam - News|.* - Chat|Settings|.* - event started|.* CD key|Steam - Self Updater|Screenshot Uploader|Steam Guard - Computer Authorization Required)$";
    };
    float = true;
  }
  {
    name = "steam-keyboard-float";
    match.title = "^Steam Keyboard$";
    float = true;
  }
  {
    name = "steam-empty-title-nofocus";
    match = {
      class = "^Steam$";
      title = "^$";
    };
    no_focus = true;
  }
  {
    name = "ws1-foobar2000";
    match.class = "^foobar2000\\.exe$";
    workspace = 1;
    tile = true;
  }
  {
    name = "ws2-browsers";
    match.class = "(?i)^(firefox|floorp|zen|brave-browser|chromium-browser|google-chrome|chrome)$";
    workspace = 2;
  }
  {
    name = "ws3-vesktop";
    match.class = "^[Vv]esktop$";
    workspace = 3;
  }
  {
    name = "ws3-discord-phoenix";
    match.class = "com.discord.libdiscord";
    workspace = 3;
  }
  {
    name = "ws4-telegram";
    match.class = "^(TelegramDesktop|telegram-desktop)$";
    workspace = 4;
  }
  {
    name = "telegram-media-float";
    match = {
      class = "^(TelegramDesktop|telegram-desktop)$";
      title = "^Media viewer$";
    };
    float = true;
  }
  {
    name = "ws7-qbittorrent";
    match.class = "^(qbittorrent|org\\.qbittorrent\\.qbittorrent)$";
    workspace = 7;
  }
  {
    name = "ws9-music";
    match.class = "^([Ss]potify|org\\.fooyin\\.fooyin|tidal-hifi)$";
    workspace = 9;
  }
  {
    name = "ws10-mail";
    match.class = "^([Tt]hunderbird|org\\.mozilla\\.thunderbird|net\\.thunderbird\\.Thunderbird|eu\\.betterbird\\.Betterbird)$";
    workspace = 10;
  }
  {
    name = "bitwarden-float";
    match.title = "(?i).*bitwarden password manager.*";
    float = true;
    center = true;
    pin = true;
  }
  {
    name = "notification-toasts-nofocus";
    match.title = "(?i)^notificationtoasts";
    no_focus = true;
  }
  {
    name = "xdg-portal-gtk-float";
    match.class = "^Xdg-desktop-portal-gtk$";
    float = true;
  }
  {
    name = "keepassxc-float";
    match = {
      class = "^(org\\.keepassxc\\.KeePassXC|KeePassXC)$";
      title = "^(Generate Password|(?i).*browser access request.*)$";
    };
    float = true;
  }
]
