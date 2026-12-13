{ lib, pkgs, ... }:
let
  notifier = pkgs.writeShellApplication {
    name = "weasel-storage-notify";
    runtimeInputs = [
      pkgs.python3
      pkgs.libnotify
    ];
    text = "exec python3 ${../scripts/weasel-btrfs-health.py} notify";
  };
in
{
  systemd.user.services.weasel-storage-notify = {
    Unit.Description = "Notify on persistent Btrfs allocation pressure";
    Service = {
      Type = "oneshot";
      ExecStart = "${notifier}/bin/weasel-storage-notify";
    };
  };
  systemd.user.timers.weasel-storage-notify = {
    Unit.Description = "Check the current Btrfs health receipt";
    Timer = {
      OnStartupSec = "3min";
      OnUnitActiveSec = "5min";
    };
    Install.WantedBy = [ "timers.target" ];
  };
  # Keep the old files for recovery, but retire only the known obsolete timer.
  # The paused Factorio Companion source remains untouched.
  home.activation.retireLegacyStorageNotifier = lib.hm.dag.entryAfter [ "reloadSystemd" ] ''
    legacy="$HOME/.config/systemd/user/development-storage-watch.service"
    if [[ -f "$legacy" ]] && ${pkgs.gnugrep}/bin/grep -Fq \
      '/factorio-coop-agent-plan/tools/storage-maintenance.py" check --notify' "$legacy"; then
      runtimeDir="/run/user/$(${pkgs.coreutils}/bin/id -u)"
      if [[ -S "$runtimeDir/bus" ]]; then
        XDG_RUNTIME_DIR="$runtimeDir" DBUS_SESSION_BUS_ADDRESS="unix:path=$runtimeDir/bus" \
          $DRY_RUN_CMD ${pkgs.systemd}/bin/systemctl --user disable --now development-storage-watch.timer
      else
        # Boot activation can precede the user bus. Remove only the legacy enablement.
        oldLink="$HOME/.config/systemd/user/timers.target.wants/development-storage-watch.timer"
        if [[ -L "$oldLink" ]]; then
          $DRY_RUN_CMD ${pkgs.coreutils}/bin/rm -- "$oldLink"
        fi
      fi
    fi
  '';
}
