{ pkgs, osConfig, lib, ... }:
let
  host = osConfig.networking.hostName;
  setup = pkgs.writeShellScriptBin "archie-setup" ''
    state="''${XDG_STATE_HOME:-$HOME/.local/state}/archie-setup"
    mkdir -p "$state"
    if [[ $1 == --login && -e $state/done ]]; then exit 0; fi
    run() {
      case "$1" in
        tailscale) sudo tailscale up ;;
        github) gh auth login && gh auth setup-git ;;
        signing) gpg --list-secret-keys; echo "Import your Git signing key or run gpg --full-generate-key." ;;
        containers) sudo incus admin init ;;
        rust) rustup default stable ;;
        codex) codex login ;;
        share) echo "Manually create /etc/samba/media.creds as described in README.md" ;;
        fingerprint) fprintd-enroll ;;
        secureboot) sudo sbctl status; echo "In firmware Setup Mode, run sudo enroll-secure-boot" ;;
      esac
    }
    tasks=(tailscale github signing containers rust codex share
      ${lib.optionalString osConfig.services.fprintd.enable "fingerprint"}
      ${lib.optionalString (osConfig.boot.lanzaboote.enable or false) "secureboot"})
    while true; do
      echo "Welcome to ${host}. Choose a task, then confirm when finished."
      for task in "''${tasks[@]}"; do
        mark=' '
        [[ -f "$state/$task" ]] && mark=x
        echo "[$mark] $task"
      done
      echo "later = remind me next login | done = stop reminders | reset = clear ticks"
      read -rp "> " choice || exit
      case "$choice" in
        later) exit 0 ;;
        done) touch "$state/done"; exit 0 ;;
        reset) for item in done "''${tasks[@]}"; do rm -f "$state/$item"; done ;;
        *) for task in "''${tasks[@]}"; do
             if [[ $choice == "$task" ]]; then
               run "$task" || echo "Command failed. You can retry later."
               read -rp "Mark $task complete? [y/N] " answer || exit
               [[ $answer == [yY] ]] && touch "$state/$task"
             fi
           done ;;
      esac
    done
  '';
  launch = pkgs.writeShellScript "first-login" ''
    if [[ ! -e "''${XDG_STATE_HOME:-$HOME/.local/state}/archie-setup/done" ]]; then
      exec ${pkgs.kdePackages.konsole}/bin/konsole -e ${setup}/bin/archie-setup --login
    fi
  '';
in
{
  home.packages = [ setup ];
  xdg.configFile."autostart/archie-setup.desktop".text = ''
    [Desktop Entry]
    Type=Application
    Name=Finish setting up ${host}
    Exec=${launch}
    OnlyShowIn=KDE;
  '';
}
