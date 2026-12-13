{ pkgs, pkgsUnstable }:
pkgsUnstable.stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "proton-pass-cli";
  version = "2.8.0";

  src = pkgs.fetchurl {
    url = "https://proton.me/download/pass-cli/${finalAttrs.version}/pass-cli-linux-x86_64";
    hash = "sha256-ghkIijyz7HXy4wAa/xi5KTmw9flXYDEJxlwJkQ9M0KY=";
  };

  dontUnpack = true;
  dontBuild = true;
  nativeBuildInputs = [
    pkgsUnstable.autoPatchelfHook
    pkgsUnstable.makeWrapper
  ];
  buildInputs = [
    pkgsUnstable.stdenv.cc.cc.lib
    pkgsUnstable.dbus
  ];

  installPhase = ''
    runHook preInstall
    install -Dm755 "$src" "$out/bin/pass-cli"
    runHook postInstall
  '';

  postFixup = ''
    wrapProgram "$out/bin/pass-cli" --prefix PATH : ${
      pkgsUnstable.lib.makeBinPath [ pkgsUnstable.dbus ]
    }
  '';

  meta = {
    description = "Proton Pass CLI, official binary distribution";
    homepage = "https://proton.me/pass";
    mainProgram = "pass-cli";
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ pkgsUnstable.lib.sourceTypes.binaryNativeCode ];
  };
})
