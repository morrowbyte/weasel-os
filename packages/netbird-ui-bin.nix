{
  lib,
  stdenv,
  fetchurl,
  rpmextract,
  autoPatchelfHook,
  wrapGAppsHook4,
  cairo,
  gsettings-desktop-schemas,
  glib,
  gtk4,
  libsoup_3,
  webkitgtk_6_0,
  xorg,
  desktopName ? "Netbird",
  daemonSocket ? "unix:///var/run/netbird.sock",
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "netbird-ui-bin";
  version = "0.84.1";

  src = fetchurl {
    url = "https://github.com/netbirdio/netbird/releases/download/v${finalAttrs.version}/netbird-ui_${finalAttrs.version}_linux_amd64.rpm";
    hash = "sha256-siUNDXa8oDOGt0TRcUK7ZljShDbadZdoA5DCD2u+FmI=";
  };

  dontUnpack = true;
  dontBuild = true;

  nativeBuildInputs = [
    rpmextract
    autoPatchelfHook
    wrapGAppsHook4
  ];

  buildInputs = [
    cairo
    gsettings-desktop-schemas
    glib
    gtk4
    libsoup_3
    webkitgtk_6_0
    xorg.libX11
  ];

  installPhase = ''
    runHook preInstall
    rpmextract "$src"
    install -Dm755 usr/bin/netbird-ui "$out/bin/netbird-ui"
    install -Dm644 usr/share/applications/org.wails.netbird.desktop \
      "$out/share/applications/netbird.desktop"
    install -Dm644 usr/share/pixmaps/netbird.png \
      "$out/share/pixmaps/netbird.png"
    # Preserve the vendor icon at the fixed path used by NixOS client wrappers.
    install -Dm644 usr/share/pixmaps/netbird.png \
      "$out/share/icons/hicolor/256x256/apps/netbird.png"
    # NixOS substitutes these exact base Name/Exec/Icon fields per client.
    substituteInPlace "$out/share/applications/netbird.desktop" \
      --replace-fail "Exec=env WEBKIT_DISABLE_DMABUF_RENDERER=1 /usr/bin/netbird-ui" "Exec=netbird-ui"
    ${lib.optionalString (desktopName != "NetBird") ''
      substituteInPlace "$out/share/applications/netbird.desktop" \
        --replace-fail "Name=NetBird" ${lib.escapeShellArg "Name=${desktopName}"}
    ''}
    runHook postInstall
  '';

  preFixup = ''
    gappsWrapperArgs+=(
      --set WEBKIT_DISABLE_DMABUF_RENDERER 1
      --set-default NB_DAEMON_ADDR ${lib.escapeShellArg daemonSocket}
    )
  '';

  meta = {
    description = "Pinned NetBird desktop UI binary";
    homepage = "https://netbird.io";
    license = lib.licenses.bsd3;
    mainProgram = "netbird-ui";
    platforms = [ "x86_64-linux" ];
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
  };
})
