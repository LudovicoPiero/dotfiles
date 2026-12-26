{
  lib,
  pkgs,
  ...
}:
let
  inherit (lib) getExe;
in
{
  hm.programs.fish.interactiveShellInit = ''
    # Disable greeting
    function fish_greeting
    end

    set -gx EDITOR nvim

    ${getExe pkgs.nix-your-shell} fish | source

    set -p fish_function_path ${pkgs.fishPlugins.fzf-fish}/share/fish/vendor_functions.d
    set -p fish_complete_path ${pkgs.fishPlugins.fzf-fish}/share/fish/vendor_completions.d
    source ${pkgs.fishPlugins.fzf-fish}/share/fish/vendor_conf.d/fzf.fish

    if functions -q fzf_configure_bindings
      fzf_configure_bindings --directory=\eF --git_log=\cg --history=\cr --variables=\cv
    end

    # Key bindings (Old fish behavior)
    bind alt-backspace backward-kill-word
    bind ctrl-alt-h backward-kill-word
    bind ctrl-backspace backward-kill-token
    bind alt-delete kill-word
    bind ctrl-delete kill-token
  '';
}
