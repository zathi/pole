{
  lib,
  stdenvNoCC,
  makeWrapper,
  coreutils,
  dbus,
  fd,
  quickshell,
  systemd,
  util-linux,
  wl-clipboard,
  wtype,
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
    # coreutils: bin/pole itself, and ls. dbus: dbus-monitor. systemd: busctl, udevadm.
    # util-linux: setpriv, so what the services start ends with Pole (Tied.qml).
    # The launcher: fd finds files, wl-clipboard copies, wtype pastes.
    wrapProgram $out/bin/pole --prefix PATH : ${
      lib.makeBinPath [
        coreutils
        dbus
        fd
        quickshell
        systemd
        util-linux
        wl-clipboard
        wtype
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
