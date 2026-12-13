{
  pkgs,
  src,
  home,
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
