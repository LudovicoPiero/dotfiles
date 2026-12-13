{
  pkgs,
  lib,
  inputs,
  ...
}:
let
  _ = lib.getExe;
in
{
  programs.fish.enable = true;
  programs.command-not-found.enable = false;
  users.users.vo.shell = pkgs.fish;

  hm = {
    imports = [
      inputs.nix-index-database.homeModules.default
    ];
    programs.nix-index-database.comma.enable = true;
    programs.nix-index = {
      enable = true;
      enableFishIntegration = true;
      package = inputs.nix-index-database.packages.${pkgs.stdenv.hostPlatform.system}.nix-index-with-db;
    };

    programs.zoxide = {
      enable = true;
    };

    programs.fzf = {
      enable = true;
    };
    programs.direnv = {
      enable = true;
      nix-direnv.enable = true;
    };

    programs.fish = {
      enable = true;

      interactiveShellInit = ''
        # Disable greeting
        function fish_greeting
        end

        set -gx EDITOR nvim

        ${_ pkgs.starship} init fish | source
        ${_ pkgs.nix-your-shell} fish | source
        ${_ pkgs.any-nix-shell} fish --info-right | source
        ${_ pkgs.zoxide} init fish | source
        ${_ pkgs.direnv} hook fish | source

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

      shellAliases = {
        v = "nvim";
        c = "cd $HOME/Code/nixconfig/";

        bb = "${pkgs.nh}/bin/nh os boot $HOME/Code/nixconfig";
        bs = "${pkgs.nh}/bin/nh os switch $HOME/Code/nixconfig";

        l = "${pkgs.eza}/bin/eza --icons=always --git -l";
        t = "${pkgs.eza}/bin/eza --icons=always --git --tree";
        ls = "${pkgs.eza}/bin/eza --icons=always --git";
        la = "${pkgs.eza}/bin/eza --icons=always --git -a";
        ll = "${pkgs.eza}/bin/eza --icons=always --git -l";
        lt = "${pkgs.eza}/bin/eza --icons=always --git --tree";

        # Git shortcuts
        g = "git";
        ga = "git add";
        gaa = "git add --all";
        gb = "git branch";
        gc = "git commit -v";
        gcm = "git commit -m";
        gco = "git checkout";
        gd = "git diff";
        gf = "git fetch";
        gl = "git log --oneline --graph --decorate";
        gp = "git push";
        gpl = "git pull";
        gst = "git status";
      };

      functions = {
        fe = {
          body = ''
            set pattern (or $argv[1] "")
            set selected_file ( ${pkgs.ripgrep}/bin/rg --no-heading --line-number "$pattern" | \
                ${pkgs.fzf}/bin/fzf --delimiter : --with-nth 1,2,3 \
                    --preview "${pkgs.bat}/bin/bat --style=numbers --color=always {1} --highlight-line {2}" )

            if test -n "$selected_file"
                set file (string split -f1 ":" $selected_file)
                set line (string split -f2 ":" $selected_file)
                nvim +$line $file
            end
          '';
        };

        fef = {
          body = ''
            set dir (or $argv[1] .)
            set selected_file ( ${pkgs.ripgrep}/bin/rg --files $dir \
                | ${pkgs.fzf}/bin/fzf --preview "${pkgs.bat}/bin/bat --style=numbers --color=always {}" )

            if test -n "$selected_file"
                nvim $selected_file
            end
          '';
        };

        extract = {
          body = ''
            if test (count $argv) -eq 0
              printf 'Usage: extract <archive> [...]\n' >&2
              return 2
            end

            for archive in $argv
              set archive_lower (string lower -- "$archive")
              switch "$archive_lower"
                case '*.zip'
                  ${_ pkgs.unzip} "$archive"; or return $status
                case '*.tar.gz' '*.tgz'
                  ${_ pkgs.gnutar} --use-compress-program=${_ pkgs.gzip} -xf "$archive"; or return $status
                case '*.tar.bz2' '*.tbz2'
                  ${_ pkgs.gnutar} --use-compress-program=${lib.getExe' pkgs.bzip2 "bzip2"} -xf "$archive"; or return $status
                case '*.tar.xz' '*.txz'
                  ${_ pkgs.gnutar} --use-compress-program=${lib.getExe' pkgs.xz "xz"} -xf "$archive"; or return $status
                case '*.tar.zst' '*.tzst'
                  ${_ pkgs.gnutar} --use-compress-program=${_ pkgs.zstd} -xf "$archive"; or return $status
                case '*.rar'
                  ${_ pkgs.unrar} x "$archive"; or return $status
                case '*'
                  printf 'extract: unsupported archive format: %s\n' "$archive" >&2
                  return 2
              end
            end
          '';
        };

        run = "nix run nixpkgs#$argv[1] -- $argv[2..-1]";
        "watchLive" =
          let
            args = "--hwdec=dxva2 --gpu-context=d3d11 --no-keepaspect-window --keep-open=no --force-window=yes --force-seekable=yes --hr-seek=yes --hr-seek-framedrop=yes";
          in
          "${_ pkgs.streamlink} --player ${_ pkgs.mpv} --twitch-disable-hosting --twitch-low-latency --player-args \"${args}\" --player-continuous-http --player-no-close --hls-live-edge 2 --stream-segment-threads 2 --retry-open 15 --retry-streams 15 $argv best -a --ontop -a --no-border";
      };
    };
  };
}
