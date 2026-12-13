{ pkgs, ... }:
let
  requireUnlockedKeyring = pkgs.writeShellScript "proton-mail-bridge-require-unlocked-keyring" ''
    status="$("${pkgs.systemd}/bin/busctl" --user --timeout=3s get-property \
      org.freedesktop.secrets /org/freedesktop/secrets/aliases/default \
      org.freedesktop.Secret.Collection Locked 2>/dev/null)" || status=""
    if [ "$status" != "b false" ]; then
      echo "Waiting for the default Secret Service collection to unlock." >&2
      exit 1
    fi
  '';
in
{
  # Bootstrap installs this exact task-owned unit before the next OS switch.
  xdg.configFile."systemd/user/proton-mail-bridge.service".force = true;

  # The headless user service is the single Bridge instance. Mask the GUI
  # autostart entry by desktop-file ID, including any store-provided copy.
  xdg.configFile."autostart/ProtonMailBridge.desktop" = {
    force = true;
    text = ''
      [Desktop Entry]
      Type=Application
      Name=Proton Mail Bridge
      Hidden=true
    '';
  };

  # A lingering user manager can start before login unlocks the keyring.
  # Fail this one short attempt and retry rather than let Bridge open its
  # no-keyring fallback vault with a different certificate and no account.
  xdg.configFile."proton-mail-agent/require-unlocked-keyring" = {
    force = true;
    source = requireUnlockedKeyring;
  };
  xdg.configFile."systemd/user/proton-mail-bridge.service.d/10-unlocked-keyring.conf" = {
    force = true;
    text = ''
      [Service]
      ExecStartPre=%E/proton-mail-agent/require-unlocked-keyring
    '';
  };

  systemd.user.services.proton-mail-bridge = {
    Unit = {
      Description = "Proton Mail Bridge for local mail clients";
      After = [ "dbus.socket" ];
      Wants = [ "dbus.socket" ];
    };
    Service = {
      Type = "simple";
      ExecStart = "${pkgs.protonmail-bridge-gui}/lib/bridge --noninteractive";
      Environment = [
        "XDG_RUNTIME_DIR=%t"
        "DBUS_SESSION_BUS_ADDRESS=unix:path=%t/bus"
      ];
      UMask = "0077";
      NoNewPrivileges = true;
      Restart = "on-failure";
      RestartSec = 15;
    };
    Install.WantedBy = [ "default.target" ];
  };
}
