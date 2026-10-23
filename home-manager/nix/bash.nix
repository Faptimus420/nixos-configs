{ ... }:

{
  programs.bash = {
    #bshrcExtra = "";
    historyControl = [ "ignoreboth" ];
    sessionVariables = {
      HISTTIMEFORMAT="%F %T ";
    };
  };
}