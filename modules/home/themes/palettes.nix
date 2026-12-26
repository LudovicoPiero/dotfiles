{
  inputs,
  pkgs,
  lib,
}:
let
  inherit (inputs) basix;
  system = pkgs.stdenv.hostPlatform.system;
  firefoxAddons = inputs.firefox-addons.packages.${system};

  normalize = basix.lib.normalizeHex;

  mkBasixTheme =
    {
      slug,
      name,
      base16,
      upstream ? null,
    }:
    if upstream != null then
      {
        name = basix.lib.mkThemeName upstream.slug;
        package = basix.themePackages.${system}.${upstream.system}.${upstream.slug};
      }
    else
      let
        basixLib = basix.lib;
        scheme = {
          inherit name;
          palette = base16;
        };
        mkGtk = pkgs.callPackage "${basix}/packages/gtk/package.nix" { inherit basixLib; };
        mkKvantum = pkgs.callPackage "${basix}/packages/kvantum/package.nix" { inherit basixLib; };
      in
      {
        name = basixLib.mkThemeName slug;
        package = pkgs.symlinkJoin {
          name = "basix-theme-${basixLib.sanitizeSlug slug}";
          paths = [
            (mkGtk { inherit slug scheme; })
            (mkKvantum { inherit slug scheme; })
          ];
        };
      };

  mkVesktopCss =
    { name, colors }:
    pkgs.writeText "${lib.strings.sanitizeDerivationName name}.theme.css" ''
      /**
       * @name ${name}
       * @description Generated from NixOS theme palette
       */
      :root,
      .theme-dark {
        --background-primary: ${colors.base};
        --background-secondary: ${colors.mantle};
        --background-secondary-alt: ${colors.crust};
        --background-tertiary: ${colors.crust};
        --background-accent: ${colors.surface1};
        --background-floating: ${colors.mantle};
        --background-modifier-hover: ${colors.surface0};
        --background-modifier-active: ${colors.surface1};
        --background-modifier-selected: ${colors.surface1};
        --channeltextarea-background: ${colors.surface0};
        --text-normal: ${colors.text};
        --text-muted: ${colors.surface2};
        --header-primary: ${colors.text};
        --header-secondary: ${colors.lavender};
        --interactive-normal: ${colors.text};
        --interactive-hover: ${colors.rosewater};
        --interactive-active: ${colors.accent};
        --brand-experiment: ${colors.accent};
      }
    '';

  mkTheme =
    slug:
    {
      name,
      palette,
      accent ? "mauve",
      accent2 ? "blue",
      basixUpstream ? null,
      gtk ? null,
      kvantum ? null,
      icons ? null,
      cursor ? null,
      neovim ? {
        colorscheme = null;
      },
      bat ? "base16",
      vscode ? {
        theme = "Default Dark Modern";
        extension = null;
        extraSettings = { };
      },
      vesktop ? null,
      thunderbird ? null,
      firefox ? null,
      fcitx5 ? {
        package = null;
        name = "default-dark";
      },
      sddm ? null,
    }:
    let
      rawHex = builtins.mapAttrs (_: normalize) palette;
      hex = rawHex // {
        accent = rawHex.${accent};
        accent2 = rawHex.${accent2};
      };
      colors = builtins.mapAttrs (_: value: "#${value}") hex;

      base16 = {
        base00 = colors.base;
        base01 = colors.mantle;
        base02 = colors.surface0;
        base03 = colors.surface1;
        base04 = colors.surface2;
        base05 = colors.text;
        base06 = colors.rosewater;
        base07 = colors.lavender;
        base08 = colors.red;
        base09 = colors.peach;
        base0A = colors.yellow;
        base0B = colors.green;
        base0C = colors.teal;
        base0D = colors.blue;
        base0E = colors.mauve;
        base0F = colors.pink;
      };

      basixTheme = mkBasixTheme {
        inherit slug name base16;
        upstream = basixUpstream;
      };

      resolvedGtk = if gtk != null then gtk else basixTheme;
      resolvedKvantum = if kvantum != null then kvantum else basixTheme;
      resolvedIcons =
        if icons != null then
          icons
        else
          {
            name = "Papirus-Dark";
            package = pkgs.papirus-icon-theme;
          };
      resolvedCursor =
        if cursor != null then
          cursor
        else
          {
            name = "catppuccin-mocha-dark-cursors";
            package = pkgs.catppuccin-cursors.mochaDark;
            size = 24;
          };
      resolvedVesktop =
        if vesktop != null then
          vesktop
        else
          {
            name = "${slug}.theme";
            source = mkVesktopCss { inherit name colors; };
          };
    in
    {
      inherit
        slug
        name
        hex
        colors
        base16
        basixTheme
        bat
        neovim
        thunderbird
        firefox
        fcitx5
        sddm
        ;
      gtk = resolvedGtk;
      kvantum = resolvedKvantum;
      icons = resolvedIcons;
      cursor = resolvedCursor;
      vesktop = resolvedVesktop;
      vscode = {
        inherit (vscode) extension;
        settings = {
          "workbench.colorTheme" = vscode.theme;
          "workbench.preferredDarkColorTheme" = vscode.theme;
        }
        // (vscode.extraSettings or { });
      };
      ansi = {
        regular = [
          colors.surface1
          colors.red
          colors.green
          colors.yellow
          colors.blue
          colors.pink
          colors.teal
          colors.text
        ];
        bright = [
          colors.surface2
          colors.red
          colors.green
          colors.yellow
          colors.blue
          colors.pink
          colors.teal
          colors.lavender
        ];
      };
    };

  catppuccinPalette = basix.schemeData.base24."catppuccin-mocha".palette;
in
{
  "catppuccin-mocha" = mkTheme "catppuccin-mocha" {
    name = "Catppuccin Mocha";
    accent = "mauve";
    accent2 = "blue";
    basixUpstream = {
      system = "base24";
      slug = "catppuccin-mocha";
    };
    palette = {
      base = catppuccinPalette.base00;
      mantle = catppuccinPalette.base01;
      surface0 = catppuccinPalette.base02;
      surface1 = catppuccinPalette.base03;
      surface2 = catppuccinPalette.base04;
      text = catppuccinPalette.base05;
      rosewater = catppuccinPalette.base06;
      lavender = catppuccinPalette.base07;
      red = catppuccinPalette.base08;
      peach = catppuccinPalette.base09;
      yellow = catppuccinPalette.base0A;
      green = catppuccinPalette.base0B;
      teal = catppuccinPalette.base0C;
      blue = catppuccinPalette.base0D;
      mauve = catppuccinPalette.base0E;
      crust = catppuccinPalette.base11;
      sky = catppuccinPalette.base15;
      pink = catppuccinPalette.base17;
    };
    gtk = {
      name = "catppuccin-mocha-mauve-standard";
      package = pkgs.catppuccin-gtk.override {
        variant = "mocha";
        accents = [ "mauve" ];
      };
    };
    kvantum = {
      name = "catppuccin-mocha-mauve";
      package = pkgs.catppuccin-kvantum.override {
        variant = "mocha";
        accent = "mauve";
      };
    };
    icons = {
      name = "Papirus-Dark";
      package = pkgs.catppuccin-papirus-folders.override {
        flavor = "mocha";
        accent = "mauve";
      };
    };
    cursor = {
      name = "catppuccin-mocha-mauve-cursors";
      package = pkgs.catppuccin-cursors.mochaMauve;
      size = 24;
    };
    neovim.colorscheme = "catppuccin-mocha";
    bat = "Catppuccin Mocha";
    vscode = {
      theme = "Catppuccin Mocha";
      extension = pkgs.vscode-extensions.catppuccin.catppuccin-vsc;
      extraSettings."catppuccin.accentColor" = "mauve";
    };
    vesktop = {
      name = "catppuccin-mocha-mauve.theme";
      source = pkgs.fetchurl {
        url = "https://raw.githubusercontent.com/catppuccin/discord/0d8c7aaea33c655bb9e4c93d352a28f3baa69a75/dist/catppuccin-mocha-mauve.theme.css";
        hash = "sha256-kX6O2wxQpZvCF2RjsP4yH+Ojvijd8KJ/uCVu/VObTOg=";
      };
    };
    thunderbird =
      let
        pkg = pkgs.catppuccin.override {
          themeList = [ "thunderbird" ];
          variant = "mocha";
          accent = "mauve";
        };
      in
      {
        id = "{47f5c9df-1d03-5424-ae9e-0613b69a9d2f}";
        xpi = "${pkg}/thunderbird/mocha-mauve.xpi";
      };
    firefox = firefoxAddons.catppuccin-mocha-mauve;
    fcitx5 = {
      package = pkgs.catppuccin-fcitx5;
      name = "catppuccin-mocha-mauve";
    };
    sddm = {
      name = "catppuccin-mocha-mauve";
      package = pkgs.catppuccin-sddm.override {
        flavor = "mocha";
        accent = "mauve";
        font = "Inter";
      };
    };
  };

  "tokyo-night" = mkTheme "tokyo-night" {
    name = "Tokyo Night";
    accent = "blue";
    accent2 = "mauve";
    basixUpstream = {
      system = "base24";
      slug = "tokyo-night-dark";
    };
    palette = {
      crust = "13141c";
      mantle = "16161e";
      base = "1a1b26";
      surface0 = "24283b";
      surface1 = "414868";
      surface2 = "565f89";
      text = "c0caf5";
      rosewater = "c0caf5";
      lavender = "b4f9f8";
      red = "f7768e";
      peach = "ff9e64";
      yellow = "e0af68";
      green = "9ece6a";
      teal = "73daca";
      sky = "7dcfff";
      blue = "7aa2f7";
      mauve = "bb9af7";
      pink = "ff007c";
    };
    cursor = {
      name = "catppuccin-mocha-blue-cursors";
      package = pkgs.catppuccin-cursors.mochaBlue;
      size = 24;
    };
    neovim.colorscheme = "tokyonight-night";
    vscode = {
      theme = "Tokyo Night";
      extension = pkgs.vscode-extensions.enkia.tokyo-night;
    };
    firefox = firefoxAddons.tokyo-night-v2;
    fcitx5 = {
      package = pkgs.fcitx5-tokyonight;
      name = "Tokyonight-Storm";
    };
    sddm = {
      name = "catppuccin-mocha-blue";
      package = pkgs.catppuccin-sddm.override {
        flavor = "mocha";
        accent = "blue";
        font = "Inter";
      };
    };
  };

  "monochrome" = mkTheme "monochrome" {
    name = "Monochrome";
    accent = "mauve";
    accent2 = "surface2";
    palette = {
      crust = "050505";
      mantle = "0c0c0c";
      base = "111111";
      surface0 = "1c1c1c";
      surface1 = "2a2a2a";
      surface2 = "6e6e6e";
      text = "e6e6e6";
      rosewater = "ffffff";
      lavender = "d4d4d4";
      red = "ffffff";
      peach = "d0d0d0";
      yellow = "c2c2c2";
      green = "b0b0b0";
      teal = "a0a0a0";
      sky = "c8c8c8";
      blue = "d8d8d8";
      mauve = "f0f0f0";
      pink = "cccccc";
    };
    cursor = {
      name = "catppuccin-mocha-dark-cursors";
      package = pkgs.catppuccin-cursors.mochaDark;
      size = 24;
    };
    firefox = firefoxAddons.simple-dark-vlasak;
    sddm = {
      name = "catppuccin-mocha-lavender";
      package = pkgs.catppuccin-sddm.override {
        flavor = "mocha";
        accent = "lavender";
        font = "Inter";
      };
    };
  };
}
