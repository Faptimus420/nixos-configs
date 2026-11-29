{ ... }:

{
  programs.bash = {
    #bshrcExtra = "";
    historyControl = [ "ignoreboth" ];
    sessionVariables = {
      HISTTIMEFORMAT="%F %T ";
    };
    initExtra = ''
      case "$(cat /proc/$PPID/comm 2>/dev/null)" in
        *konsole*|sshd*) hyfetch ;;
      esac
    '';
  };
}