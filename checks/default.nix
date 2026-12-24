{
  pkgs,
  src,
  home,
  neovim,
}:
let
  # Syntax checks only need the generated text, without building every referenced application.
  syntaxFile = name: text: pkgs.writeText name (builtins.unsafeDiscardStringContext text);
  luaConfig = syntaxFile "hyprland.lua" home.xdg.configFile."hypr/hyprland.lua".text;
  fish = home.programs.fish;
  fishConfig = syntaxFile "shell.fish" (
    fish.interactiveShellInit
    + "\n"
    + pkgs.lib.concatMapAttrsStringSep "\n" (
      name: fn: "function ${name}\n${if builtins.isString fn then fn else fn.body}\nend"
    ) fish.functions
  );
in
{
  syntax =
    pkgs.runCommand "check-desktop-syntax"
      {
        nativeBuildInputs = [
          pkgs.lua5_4
          pkgs.fish
        ];
      }
      ''
        luac -p ${luaConfig}
        fish --no-config --no-execute ${fishConfig}
        touch "$out"
      '';

  neovim = pkgs.runCommand "check-neovim" { nativeBuildInputs = [ pkgs.nix.out ]; } ''
    export HOME="$TMPDIR"
    echo '{ outputs = _: {}; }' > flake.nix
    # Neovim can report a startup error and still exit successfully.
    ${neovim}/bin/nvim --headless -i NONE -n flake.nix \
      '+lua assert(vim.treesitter.language.add("nix"))' \
      '+lua assert(vim.fn.maparg("<Space>sf", "n", false, true).callback)' \
      '+lua assert(vim.wait(10000, function() return #vim.lsp.get_clients({ bufnr = 0, name = "nib" }) == 1 end), "nib did not attach")' \
      '+if !empty(v:errmsg) | cquit | endif' '+qa!'
    touch "$out"
  '';

  theme =
    let
      inherit (home) gtk qt;
      gtkPath = theme: "${theme.package}/share/themes/${theme.name}";
      kvantum = qt.kvantum.settings.General.theme;
      cursor = home.home.pointerCursor;
    in
    pkgs.runCommand "check-desktop-theme"
      {
        FZF_DEFAULT_OPTS = home.home.sessionVariables.FZF_DEFAULT_OPTS;
      }
      ''
        test -s "${gtkPath gtk.gtk2.theme}/gtk-2.0/gtkrc"
        test -s "${gtkPath gtk.gtk3.theme}/gtk-3.0/gtk.css"
        test -s "${gtkPath gtk.gtk4.theme}/gtk-4.0/gtk.css"
        test -s "${home.xdg.configFile.Kvantum.source}/${kvantum}/${kvantum}.kvconfig"
        test -s "${home.xdg.configFile.Kvantum.source}/${kvantum}/${kvantum}.svg"
        test -s "${cursor.package}/share/icons/${cursor.name}/manifest.hl"
        test -s "${cursor.package}/share/icons/${cursor.name}/cursors/left_ptr"
        ${pkgs.lib.getExe home.programs.fuzzel.package} --check-config --config=${
          home.xdg.configFile."fuzzel/fuzzel.ini".source
        }
        echo test | ${pkgs.lib.getExe home.programs.fzf.package} --filter test
        touch "$out"
      '';

  formatting = pkgs.runCommand "check-nix-format" { nativeBuildInputs = [ pkgs.nixfmt ]; } ''
    find ${src} -name '*.nix' -type f -exec nixfmt --check {} +
    touch "$out"
  '';

  media =
    pkgs.runCommand "check-media-controls"
      {
        nativeBuildInputs = [ (import ../modules/home/media.nix { inherit pkgs; }) ];
      }
      ''
        bash ${./media.sh} ${../modules/home/media.sh}
        touch "$out"
      '';
}
