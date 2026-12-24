{
  lib,
  stdenvNoCC,
  makeWrapper,
  bash,
  callPackage,
  coreutils,
  dbus,
  fd,
  ffmpeg-headless,
  geist-font,
  gnused,
  gpu-screen-recorder,
  grim,
  kdePackages,
  pipewire,
  quickshell,
  systemd,
  util-linux,
  wl-clipboard,
  wlsunset,
  wtype,
  xdg-utils,
}:

let
  frames = callPackage ./frames.nix { };
  dialogs = callPackage ./dialogs.nix { };
  mod = callPackage ./mod.nix { };
in
stdenvNoCC.mkDerivation {
  pname = "pole";
  version = lib.fileContents ../VERSION;

  src = lib.fileset.toSource {
    root = ../.;
    fileset = lib.fileset.unions [
      ../bin
      (lib.fileset.fileFilter (file: !file.hasExt "nix") ../shell)
      ../share
      ../VERSION
      ../THIRD-PARTY.md
    ];
  };

  nativeBuildInputs = [ makeWrapper ];

  dontBuild = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/share/pole
    cp -r shell $out/share/pole/shell

    # the weights livery uses, read by shell/Fonts.qml. No system font needed
    for face in Geist GeistMono; do
      for weight in Light Regular Medium; do
        install -Dm644 ${geist-font}/share/fonts/opentype/$face-$weight.otf -t $out/share/pole/shell/fonts
      done
    done

    install -Dm644 VERSION THIRD-PARTY.md -t $out/share/pole

    install -Dm755 bin/pole bin/pole-greeter -t $out/bin
    # coreutils: bin/pole itself, and ls. dbus: dbus-monitor. systemd: busctl, udevadm.
    # util-linux: setpriv, so what the services start ends with Pole (Tied.qml).
    # bash: sh, for the short scripts. The launcher: fd finds files, wl-clipboard
    # and gnused keep what is copied, wtype pastes, grim takes screenshots, and
    # xdg-utils says which browser and file manager are yours. ffmpeg: the
    # wallpapers' small copies, and the tone that tries the speakers, which pw-play
    # of pipewire plays. frames: pole-frames, the FPS over a game.
    # mod: pole-mod, a tap of Mod. wlsunset: the night light.
    # dialogs: pole-pairing, which answers Bluetooth devices.
    for program in pole pole-greeter; do
      wrapProgram $out/bin/$program --prefix PATH : ${
        lib.makeBinPath [
          bash
          coreutils
          dbus
          dialogs
          fd
          ffmpeg-headless
          frames
          gnused
          grim
          mod
          pipewire
          quickshell
          systemd
          util-linux
          wl-clipboard
          wlsunset
          wtype
          xdg-utils
        ]
      } --suffix PATH : ${lib.makeBinPath [ gpu-screen-recorder ]} \
      --prefix NIXPKGS_QT6_QML_IMPORT_PATH : ${kdePackages.kpipewire}/lib/qt-6/qml:${kdePackages.qtmultimedia}/lib/qt-6/qml \
      --prefix QT_PLUGIN_PATH : ${kdePackages.qtimageformats}/lib/qt-6/plugins
    done
    # The recorder comes last: it has to match the helper NixOS installs with it
    # (programs.gpu-screen-recorder), so the system's own wins where there is one.
    # kpipewire: org.kde.pipewire draws a window's stream in the dock's previews.
    # qtmultimedia: SoundEffect plays Pole's own sounds.
    # qtimageformats: WebP, which some wallpapers are whatever their name says.

    install -Dm644 share/systemd/pole.service $out/lib/systemd/user/pole.service
    substituteInPlace $out/lib/systemd/user/pole.service --replace-fail @bindir@ $out/bin

    runHook postInstall
  '';

  # pole-portal goes to the system's portals (nixos-module.nix), not on the PATH
  passthru = { inherit dialogs; };

  meta = {
    description = "A desktop shell for Niri, written in Quickshell";
    homepage = "https://github.com/zathi/pole";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
    mainProgram = "pole";
  };
}
