{
  imports = [ ./git.nix ./first-login.nix ];

  programs.plasma = {
    enable = true;
    workspace.lookAndFeel = "org.kde.breezedark.desktop";
    shortcuts."org.kde.konsole.desktop"."_launch" = "Ctrl+Alt+T";
  };

  home.username = "archie";
  home.homeDirectory = "/home/archie";
  home.stateVersion = "26.05";
}
