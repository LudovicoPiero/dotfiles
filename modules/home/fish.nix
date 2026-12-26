{
  pkgs,
  lib,
  inputs,
  theme,
  ...
}:
let
  inherit (lib) getExe;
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

    programs.direnv = {
      enable = true;
      nix-direnv.enable = true;
    };

    programs.fish = {
      enable = true;

      interactiveShellInit = ''
        set -l theme_fish (set -q XDG_CONFIG_HOME; and echo $XDG_CONFIG_HOME; or echo $HOME/.config)/themes/current/fish.fish
        if test -r "$theme_fish"
          source "$theme_fish"
        else
          fish_config theme choose ${theme.slug}
        end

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

      shellAliases = {
        v = "nvim";
        c = "cd \"$NH_FLAKE\"";

        bb = "${pkgs.nh}/bin/nh os boot";
        bs = "${pkgs.nh}/bin/nh os switch";
        ncheck = "nix flake check \"$NH_FLAKE\"";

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
        ndiff = {
          description = "Compare the latest two retained NixOS generations";
          body = ''
            set -l generations (printf '%s\n' /nix/var/nix/profiles/system-*-link | sort -V)
            if test (count $generations) -lt 2
              echo "Need at least two system generations" >&2
              return 1
            end
            nix store diff-closures $generations[-2] $generations[-1]
          '';
        };

        fe = {
          body = ''
            set -l pattern ""
            set -q argv[1]; and set pattern "$argv[1]"
            set -l selected_file ( ${pkgs.ripgrep}/bin/rg --no-heading --line-number -- "$pattern" . | \
                ${pkgs.fzf}/bin/fzf --delimiter : --with-nth 1,2,3 \
                    --preview "${pkgs.bat}/bin/bat --style=numbers --color=always {1} --highlight-line {2}" )

            if test -n "$selected_file"
                set -l file (string split -f1 ":" $selected_file)
                set -l line (string split -f2 ":" $selected_file)
                nvim +$line $file
            end
          '';
        };

        fef = {
          body = ''
            set -l dir .
            set -q argv[1]; and set dir "$argv[1]"
            set -l selected_file ( ${pkgs.ripgrep}/bin/rg --files -- "$dir" \
                | ${pkgs.fzf}/bin/fzf --preview "${pkgs.bat}/bin/bat --style=numbers --color=always {}" )

            if test -n "$selected_file"
                nvim $selected_file
            end
          '';
        };

        # Example: ns dig ncdu btop
        ns = {
          body = ''
            if test (count $argv) -eq 0
              printf 'Usage: ns <package> [...]\n' >&2
              return 2
            end

            echo "Starting nix shell with packages: $argv"
            nix shell nixpkgs#$argv --command fish
          '';
        };

        extract = {
          body = ''
            if test (count $argv) -eq 0
              printf 'Usage: extract <archive> [...]\n' >&2
              return 2
            end

            for archive in $argv
              set -l archive_lower (string lower -- "$archive")
              switch "$archive_lower"
                case '*.zip'
                  ${getExe pkgs.unzip} "$archive"; or return $status
                case '*.tar.gz' '*.tgz'
                  ${getExe pkgs.gnutar} --use-compress-program=${getExe pkgs.gzip} -xf "$archive"; or return $status
                case '*.tar.bz2' '*.tbz2'
                  ${getExe pkgs.gnutar} --use-compress-program=${lib.getExe' pkgs.bzip2 "bzip2"} -xf "$archive"; or return $status
                case '*.tar.xz' '*.txz'
                  ${getExe pkgs.gnutar} --use-compress-program=${lib.getExe' pkgs.xz "xz"} -xf "$archive"; or return $status
                case '*.tar.zst' '*.tzst'
                  ${getExe pkgs.gnutar} --use-compress-program=${getExe pkgs.zstd} -xf "$archive"; or return $status
                case '*.rar'
                  ${getExe pkgs.unrar} x "$archive"; or return $status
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
            args = "--hwdec=auto --no-keepaspect-window --keep-open=no --force-window=yes --force-seekable=yes --hr-seek=yes --hr-seek-framedrop=yes";
          in
          "${getExe pkgs.streamlink} --player ${getExe pkgs.mpv} --twitch-disable-hosting --twitch-low-latency --player-args \"${args}\" --player-continuous-http --player-no-close --hls-live-edge 2 --stream-segment-threads 2 --retry-open 15 --retry-streams 15 $argv best -a --ontop -a --no-border";

        vpn-on = ''
          tailscale set \
            --exit-node=oracle-tokyo \
            --exit-node-allow-lan-access=true
        '';

        vpn-off = ''
          tailscale set --exit-node=
        '';

        vpn-status = ''
          tailscale status
          echo
          curl -4 https://icanhazip.com
        '';
      };
    };
  };
}
