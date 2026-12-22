# pole-portal and pole-pairing, what the system dialogs need. nix/package.nix puts pole-pairing on the PATH of Pole; the
# NixOS module gives the portal to xdg.portal.extraPortals.
{
  stdenv,
  pkg-config,
  systemdLibs,
}:
stdenv.mkDerivation {
  pname = "pole-dialogs";
  version = "0";
  src = ../native/dialogs;
  nativeBuildInputs = [ pkg-config ];
  buildInputs = [ systemdLibs ];
  buildPhase = ''
    for name in portal pairing; do
      $CC -std=c17 -D_GNU_SOURCE -Wall -Wextra -O2 -o pole-$name $name.c $(pkg-config --cflags --libs libsystemd)
    done
  '';
  installPhase = ''
    install -Dm755 pole-portal pole-pairing -t $out/bin
    install -Dm644 pole.portal -t $out/share/xdg-desktop-portal/portals
    install -Dm644 org.freedesktop.impl.portal.desktop.pole.service -t $out/share/dbus-1/services
    substituteInPlace $out/share/dbus-1/services/*.service --replace-fail @bindir@ $out/bin
  '';
}
