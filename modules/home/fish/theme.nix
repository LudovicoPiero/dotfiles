{
  lib,
  theme ? null,
  ...
}:
{
  hm.programs.fish.interactiveShellInit = lib.mkIf (theme != null) (
    lib.mkBefore ''
      set -l theme_fish (set -q XDG_CONFIG_HOME; and echo $XDG_CONFIG_HOME; or echo $HOME/.config)/themes/current/fish.fish
      if test -r "$theme_fish"
        source "$theme_fish"
      else
        fish_config theme choose ${theme.slug}
      end
    ''
  );
}
