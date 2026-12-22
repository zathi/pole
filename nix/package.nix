{
  lib,
  stdenvNoCC,
  makeWrapper,
  bash,
  coreutils,
  dbus,
  fd,
  gnused,
  gpu-screen-recorder,
  grim,
  quickshell,
  systemd,
  util-linux,
  wl-clipboard,
  wtype,
  xdg-utils,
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
    # bash: sh, for the short scripts. The launcher: fd finds files, wl-clipboard
    # and gnused keep what is copied, wtype pastes, grim takes screenshots, and
    # xdg-utils says which browser and file manager are yours.
    wrapProgram $out/bin/pole --prefix PATH : ${
      lib.makeBinPath [
        bash
        coreutils
        dbus
        fd
        gnused
        grim
        quickshell
        systemd
        util-linux
        wl-clipboard
        wtype
        xdg-utils
      ]
    } --suffix PATH : ${lib.makeBinPath [ gpu-screen-recorder ]}
    # The recorder comes last: it has to match the helper NixOS installs with it
    # (programs.gpu-screen-recorder), so the system's own wins where there is one.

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
