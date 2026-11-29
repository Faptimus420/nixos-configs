{ vscode-extensions, ... }:

{
  #programs.vscode.profiles.default
  programs.vscode = {
    argvSettings."password-store" = "kwallet6";
    profiles.default = {
      #keybindings = ./vscode/keybindings.json; # AWAITING: 26.05 has a JSON parsing bug
      #userSettings = ./vscode/settings.json;
      keybindings = builtins.fromJSON (builtins.readFile ./vscode/keybindings.json);
      userSettings = builtins.fromJSON (builtins.readFile ./vscode/settings.json);
      #mutableUserSettings = true;
      extensions = with vscode-extensions.vscode-marketplace-release; [
        mads-hartmann.bash-ide-vscode
        ms-python.black-formatter
        streetsidesoftware.code-spell-checker
        ms-azuretools.vscode-containers
        binary-ink.dark-modern-oled-theme-set
        ms-toolsai.datawrangler
        ms-azuretools.vscode-docker
        github.vscode-pull-request-github
        haskell.haskell
        haskell.language-haskell
        ms-toolsai.jupyter
        ms-toolsai.vscode-jupyter-cell-tags
        ms-toolsai.jupyter-keymap
        ms-toolsai.jupyter-renderers
        ms-toolsai.vscode-jupyter-slideshow
        arrterian.nix-env-selector
        jnoortheen.nix-ide
        christian-kohler.path-intellisense
        ms-python.vscode-pylance
        ms-python.python
        ms-python.debugpy
        ms-python.vscode-python-envs
        reditorsupport.r
        reditorsupport.r-syntax
        ms-vscode-remote.remote-ssh
        ms-vscode-remote.remote-ssh-edit
        ms-vscode.remote-explorer
        rust-lang.rust-analyzer
        anthropic.claude-code
      ];
    };
  };
}