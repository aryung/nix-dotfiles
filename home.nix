{ config, lib, pkgs, user, treehouse, no-mistakes, ... }:

let
  dotfiles = "${config.home.homeDirectory}/.dotfiles";
  system = pkgs.stdenv.hostPlatform.system;
  axiTools = pkgs.buildNpmPackage {
    pname = "dotfiles-axi-tools";
    version = "1.0.0";
    src = ./packages/axi;
    nodejs = pkgs.nodejs_24;
    npmDepsHash = "sha256-17NmMcWlD32bc+vOthG3JqzAGMyDkQ4eGsI25W+S4dc=";
    npmFlags = [ "--ignore-scripts" ];
    dontNpmBuild = true;
    postInstall = ''
      modules="$out/lib/node_modules/dotfiles-axi-tools/node_modules"
      mkdir -p "$out/bin"
      for cli in gh-axi quota-axi; do
        entry="$modules/$cli/dist/bin/$cli.js"
        patchShebangs "$entry"
        ln -s "$entry" "$out/bin/$cli"
      done
    '';
  };
  nvmSource = pkgs.fetchFromGitHub {
    owner = "nvm-sh";
    repo = "nvm";
    rev = "v0.41.0";
    hash = "sha256-0yZneYYb5VXTr2Cm9zFK2H2/zjYs9t0CdLeltDY26gI=";
  };
in

{
  home.username = user;
  home.homeDirectory = "/Users/${user}";
  home.stateVersion = "24.11";
  home.packages = (with pkgs; [
    # cli i use constantly
    ripgrep   # fast search
    fd        # fast find
    fzf       # fuzzy finder
    jq        # json on the command line
    lazygit
    neovim
    nodejs_24
    python3
    uv
    firebase-tools
    axiTools
    # the font everything renders in
    nerd-fonts.hack
  ])
    # Both upstream flakes currently publish only Apple Silicon packages on macOS.
    ++ lib.optional (builtins.hasAttr system treehouse.packages) treehouse.packages.${system}.default
    ++ lib.optional (builtins.hasAttr system no-mistakes.packages) no-mistakes.packages.${system}.default;
  fonts.fontconfig.enable = true;
  home.sessionVariables.EDITOR = "nvim";
  home.sessionPath = [ "$HOME/.local/bin" ];
  xdg.dataFile."nvm/nvm.sh".source = "${nvmSource}/nvm.sh";
  xdg.dataFile."nvm/nvm-exec".source = "${nvmSource}/nvm-exec";

  programs.zsh = {
    enable = true;
    autosuggestion.enable = true;      # ghost text from history
    syntaxHighlighting.enable = true;  # commands turn green when valid
    initContent = ''
      bindkey '^f' autosuggest-accept
      export NVM_DIR="${config.xdg.dataHome}/nvm"
      source "$NVM_DIR/nvm.sh" --no-use
    '';
    shellAliases = {
      ".." = "cd ..";
      add = "git add .";
      push = "git push";
      pull = "git pull";
      m = "git switch main";
      cc = "claude --dangerously-skip-permissions";
      co = "codex --full-auto";
    };
  };

  programs.starship = {
    enable = true;
    settings = {
      add_newline = false;
      format = "$directory$git_branch$git_status$cmd_duration$battery$line_break$character";
      character = {
        success_symbol = "[❯](purple)";
        error_symbol = "[❯](red)";
      };
      cmd_duration.format = "[$duration]($style) ";
      battery.display = [
        { threshold = 20; style = "bold red"; }
        { threshold = 100; style = "green"; }
      ];
    };
  };

  # Edit-in-place: the real file stays in my repo, ~/.config just points at it.
  home.file.".config/wezterm".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.config/wezterm";
  home.file.".config/nvim".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.config/nvim";
  home.file.".config/herdr".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.config/herdr";
  home.file.".claude/settings.json".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.claude/settings.json";

  # Keep Pi's credential and runtime state local by linking only authored files and directories.
  home.file.".pi/agent/themes".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.pi/agent/themes";
  home.file.".pi/agent/extensions".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.pi/agent/extensions";
  home.file.".pi/agent/models.json".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.pi/agent/models.json";
  home.file.".pi/agent/settings.json".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.pi/agent/settings.json";

  home.file.".claude/CLAUDE.md".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/AGENTS.md";
  home.file.".codex/AGENTS.md".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/AGENTS.md";
  home.file.".config/opencode/AGENTS.md".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/AGENTS.md";
}
