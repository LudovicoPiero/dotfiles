{
  config,
  inputs,
  lib,
  pkgs,
  theme ? null,
  ...
}:
let
  nvimThemeInit =
    if theme == null then
      ''
        vim.g.colorscheme = "catppuccin-mocha"
      ''
    else if theme.neovim.colorscheme != null then
      ''
        vim.g.colorscheme = "${theme.neovim.colorscheme}"
      ''
    else
      ''
        vim.g.colorscheme = nil
        vim.g.theme_base16 = ${lib.generators.toLua { } theme.base16}
      '';

  nvimLua = pkgs.linkFarm "nvim-config-lua" [
    {
      name = "lua";
      path = ./lua;
    }
  ];
in
{
  imports = [ inputs.mnw.nixosModules.default ];

  environment.variables.EDITOR = "nvim";

  hm.xdg.configFile."nvim/lua" = {
    source = ./lua;
    recursive = true;
  };

  programs.mnw = {
    enable = true;
    appName = "nvim";
    aliases = [
      "vi"
      "vim"
    ];

    initLua = ''
      ${nvimThemeInit}
      vim.g.neovim_config = "${./.}"
    '';
    luaFiles = [ "${./.}/init.lua" ];

    # Nix supplies Kickstart's tools and prebuilt plugins, including native extensions.
    extraBinPath =
      with pkgs;
      [
        fd
        git
        ripgrep

        inputs.nib.packages.${stdenv.hostPlatform.system}.default
        lua-language-server
        nixfmt
        stylua
        zig
        zls
      ]
      ++ lib.optionals config.my.profiles.desktop.enable [
        wl-clipboard
        xclip
      ];

    plugins.start = [
      nvimLua
    ]
    ++ (with pkgs.vimPlugins; [
      blink-cmp
      catppuccin-nvim
      tokyonight-nvim
      conform-nvim
      fidget-nvim
      friendly-snippets
      gitsigns-nvim
      guess-indent-nvim
      luasnip
      mini-nvim
      nvim-lspconfig
      plenary-nvim
      telescope-fzf-native-nvim
      telescope-nvim
      telescope-ui-select-nvim
      todo-comments-nvim
      which-key-nvim

      (nvim-treesitter.withPlugins (p: [
        p.bash
        p.c
        p.diff
        p.html
        p.lua
        p.luadoc
        p.markdown
        p.markdown_inline
        p.nix
        p.query
        p.vim
        p.vimdoc
        p.zig
      ]))

      # Local additions to Kickstart.
      blink-cmp-copilot
      copilot-lua
      diffview-nvim
      neocord
      neogit
      nvim-autopairs
      oil-nvim
      toggleterm-nvim
      trouble-nvim
    ]);
  };
}
