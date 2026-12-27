{
  config,
  lib,
  pkgs,
  theme ? null,
  ...
}:
let
  copyCommand = lib.optionalString config.my.profiles.desktop.enable ''
    set -s copy-command '${pkgs.wl-clipboard}/bin/wl-copy'
  '';
  themeConfig = lib.optionalString (theme != null) (
    let
      inherit (theme) colors;
    in
    ''
      set -g status-style 'bg=${colors.mantle},fg=${colors.text}'
      set -g status-left-length 30
      set -g status-left '#[bg=${colors.accent},fg=${colors.base},bold] #S #[default] '
      set -g status-right ' #{b:pane_current_path}  %H:%M '
      setw -g window-status-format ' #I #W '
      setw -g window-status-current-format '#[fg=${colors.accent},bold] #I #W#{?window_zoomed_flag, Z,} '
      set -g pane-border-style 'fg=${colors.surface1}'
      set -g pane-active-border-style 'fg=${colors.accent}'

      source-file -q '${config.hm.xdg.configHome}/themes/current/tmux.conf'
    ''
  );
in
{
  hm = {
    programs.fish.shellAliases.ta = "tmux new-session -A -s main";

    programs.tmux = {
      enable = true;
      shortcut = "a";
      baseIndex = 1;
      keyMode = "vi";
      mouse = true;
      focusEvents = true;
      escapeTime = 10;
      historyLimit = 50000;
      terminal = "tmux-256color";

      extraConfig = ''
        set -as terminal-features ',beer*:RGB,xterm-ghostty:RGB'
        set -g renumber-windows on

        # Keep the working directory when opening a pane or window.
        bind v split-window -v -c "#{pane_current_path}"
        bind \; split-window -h -c "#{pane_current_path}"
        bind c new-window -c "#{pane_current_path}"

        bind -n M-h resize-pane -L 2
        bind -n M-j resize-pane -D 2
        bind -n M-k resize-pane -U 2
        bind -n M-l resize-pane -R 2

        # Beer sends distinct sequences for Ctrl+Shift+H/J/K/L so plain
        # Ctrl+H/J/K/L still reach Fish and Neovim.
        set -s user-keys[0] "\e[9001~"
        set -s user-keys[1] "\e[9002~"
        set -s user-keys[2] "\e[9003~"
        set -s user-keys[3] "\e[9004~"
        bind -n User0 select-pane -L
        bind -n User1 select-pane -D
        bind -n User2 select-pane -U
        bind -n User3 select-pane -R

        bind ] copy-mode
        bind P paste-buffer
        ${copyCommand}bind -T copy-mode-vi v send-keys -X begin-selection
        bind -T copy-mode-vi y send-keys -X copy-pipe-and-cancel
        bind -T copy-mode-vi MouseDragEnd1Pane send-keys -X copy-pipe-and-cancel

        ${themeConfig}
      '';
    };
  };
}
