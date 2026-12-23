# pole-mod, which says when Super was tapped on its own. On the PATH of Pole.
{
  runCommandCC,
  pkg-config,
  systemdLibs,
  wayland,
  wayland-protocols,
  wayland-scanner,
}:

runCommandCC "pole-mod"
  {
    nativeBuildInputs = [
      pkg-config
      wayland-scanner
    ];
    buildInputs = [
      systemdLibs
      wayland
      wayland-protocols
    ];
  }
  ''
    xml=$(pkg-config --variable=pkgdatadir wayland-protocols)/staging/ext-idle-notify/ext-idle-notify-v1.xml
    wayland-scanner client-header $xml ext-idle-notify-v1.h
    wayland-scanner private-code $xml ext-idle-notify-v1.c
    mkdir -p $out/bin
    $CC -std=c17 -D_GNU_SOURCE -Wall -Wextra -O2 -I. -o $out/bin/pole-mod \
      ${../native/mod/mod.c} ext-idle-notify-v1.c $(pkg-config --cflags --libs libsystemd wayland-client)
  ''
