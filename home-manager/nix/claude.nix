{ pkgs, ... }:

{
  programs.claude-code = {
    context = ''
      When writing the Markdown execution plans, you may edit them when updates are needed. However, don't fully overwrite them with new contents when a big plan shift happens - make a new plan file instead.
    '';
    lspServers = {
      nix = {
        command = "nixd";
        extensionsToLanguage = {
          ".nix" = "nix";
        };
      };
      python = {
        args = [ "-c" "pylsp" ];
        command = "conda-shell";
        extensionsToLanguage = {
          ".py" = "python";
          ".pyi" = "python";
        };
      };
      r = {
        args = [
          "--slave"
          "-e"
          "languageserver::run()"
        ];
        command = "R";
        extensionsToLanguage = {
          ".r" = "r";
          ".R" = "r";
          ".Rmd" = "r";
        };
      };
      rust = {
        command = "rust-analyzer";
        extensionsToLanguage = {
          ".rs" = "rust";
        };
      };
      haskell = {
        args = [ "--lsp" ];
        command = "haskell-language-server-wrapper";
        extensionsToLanguage = {
          ".hs" = "haskell";
          ".lhs" = "haskell";
        };
      };
      bash = {
        args = [ "start" ];
        command = "bash-language-server";
        extensionsToLanguage = {
          ".sh" = "bash";
          ".bash" = "bash";
        };
      };

    };
    mcpServers = {
      nixos = {
        command = "nix";
        args = [ "run" "github:utensils/mcp-nixos" "--" ];
      };

    };
    settings = {
      #attribution = {};
      autoConnectIde = true;
      autoScrollEnabled = false;
      autoUpdatesChannel = "stable";
      awaySummaryEnabled = false;
      permissions = {
        allow = [
          "WebSearch"
          "WebFetch"
          "mcp__nixos"
          "Read(//home/patrik/**)"
          "Read(//nix/**)"
          "Read(//etc/**)"
          "Read(//run/**)"
          "Bash(git diff *)"
          "Bash(git log *)"
          "Bash(git show *)"
          "Bash(git status *)"
          "Bash(git blame *)"
        ];
        ask = [
          "Read(//home/patrik/Documents/**)"
          "Read(//var/**)"
          "Bash(rm *)"
          "Bash(git branch *)"
          "Bash(git add *)"
          "Bash(git checkout *)"
          "Bash(git cherry-pick *)"
          "Bash(git clone *)"
          "Bash(git commit *)"
          "Bash(git init *)"
          "Bash(git merge *)"
          "Bash(git mv *)"
          "Bash(git pull *)"
          "Bash(git push *)"
          "Bash(git rebase *)"
          "Bash(git revert *)"
          "Bash(git rm *)"
          "Bash(git stash *)"
          "Bash(git switch *)"
          "Bash(git config *)"
          "Bash(nixos-rebuild *)"
        ];
        deny = [
          "Read(//home/patrik/.ssh/**)"
          "Read(//home/patrik/.gnupg/**)"
          "Read(//home/patrik/.smbcreds)"
          "Read(//home/patrik/.config/sops/**)"
          "Read(//persistent/*)"
          "Read(//snapshots/*)"
          "Read(//mnt/old_roots)"
        ];
        defaultMode = "plan";
      };
      #sandbox = {};
      timeFormat = "24-hour";
    };
  };

  # MCP server packages
  home.packages = with pkgs; [
    mcp-nixos
    #mcp-server-filesystem
    #mcp-server-git
  ];
}