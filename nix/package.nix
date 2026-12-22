{
  lib,
  stdenvNoCC,
  makeWrapper,
  coreutils,
  dbus,
  quickshell,
  systemd,
}:

stdenvNoCC.mkDerivation {
  pname = "pole";
  version = "0.0.0";

  src = lib.fileset.toSource {
    root = ../.;
    fileset = lib.fileset.unions [
      ../bin
      ../shell
      ../share
    ];
  };

  nativeBuildInputs = [ makeWrapper ];

  dontBuild = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/share/pole
    cp -r shell $out/share/pole/shell
    cp -r share/pole/. $out/share/pole/

    install -Dm755 bin/pole $out/bin/pole
    # coreutils: the launcher, and ls. dbus: dbus-monitor. systemd: busctl, udevadm.
    wrapProgram $out/bin/pole --prefix PATH : ${
      lib.makeBinPath [
        coreutils
        dbus
        quickshell
        systemd
      ]
    }

    install -Dm644 share/systemd/pole.service $out/lib/systemd/user/pole.service
    substituteInPlace $out/lib/systemd/user/pole.service --replace-fail @bindir@ $out/bin

    runHook postInstall
  '';

  meta = {
    description = "A desktop shell for Niri, written in Quickshell";
    platforms = lib.platforms.linux;
    mainProgram = "pole";
  };
}
