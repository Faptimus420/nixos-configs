{ ... }:

{
  programs.bash = {
    #bshrcExtra = "";
    historyControl = [ "ignoreboth" ];
    sessionVariables = {
      HISTTIMEFORMAT="%F %T ";
    };
    initExtra = ''
      if [ "$SHLVL" -eq 1 ]; then
        hyfetch
      fi
    '';
  };
}