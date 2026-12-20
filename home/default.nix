{
  inputs,
  lib,
  pkgs,
  ...
}:
let
  inherit (pkgs.stdenv.hostPlatform) isDarwin isLinux;
in
{
  imports = [
    inputs.nix-index-database.homeModules.default
  ];

  home.stateVersion = "25.05";

  home.packages =
    (with pkgs; [
      btop
      cloc
      curl
      devenv
      elan
      gh
      jq
      nixd
      ripgrep
      tree
      zigpkgs.default
    ])
    ++ lib.optionals isLinux [
      pkgs.claude-code
      pkgs.codex
    ];

  home.sessionPath = [ "$HOME/.local/bin" ];

  programs.nix-index-database.comma.enable = true;
  programs.starship.enable = true;
  programs.zoxide.enable = true;

  programs.bash = {
    enable = isLinux;
    package = null;
    historyControl = [
      "ignoreboth"
      "erasedups"
    ];
    historyFileSize = 100000;
    historySize = 100000;
  };

  programs.fish = {
    enable = isDarwin;
    shellInit = ''
      if test -n "$REX_BIN_DIR"
        fish_add_path --path --prepend --move "$REX_BIN_DIR"
      end
    '';
  };

  programs.zsh = {
    enable = isDarwin;
    package = null;
    initContent = ''
      if [[ -n "$REX_BIN_DIR" ]]; then
        typeset -U path
        path=("$REX_BIN_DIR" "$path[@]")
      fi
    '';
  };

  programs.git = {
    enable = true;
    settings = {
      color.ui = true;
      init.defaultBranch = "main";
      user.email = "hello@leeghimire.com";
      user.name = "Lee Ghimire";
    };
  };

  programs.neovim = {
    enable = true;
    defaultEditor = true;
    vimAlias = true;
    withPython3 = false;
    withRuby = false;
    initLua = builtins.readFile ./nvim/init.lua;
    plugins = with pkgs.vimPlugins; [
      blink-cmp
      lean-nvim
      nvim-lspconfig
      nvim-web-devicons
      oil-nvim
      telescope-nvim
      vim-fugitive
      (nvim-treesitter.withPlugins (
        p: with p; [
          c
          cpp
          css
          go
          html
          javascript
          nix
          python
          rust
          tsx
          typescript
          zig
        ]
      ))
      (pkgs.neovimUtils.grammarToPlugin pkgs.tree-sitter-grammars.tree-sitter-lean)
    ];
  };
}
