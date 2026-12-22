{
  runCommandCC,
  libxcb,
  xorgproto,
}:

# counts the frames a game shows, for the strip over it
runCommandCC "pole-frames"
  {
    buildInputs = [
      libxcb
      xorgproto
    ];
  }
  ''
    mkdir -p $out/bin
    $CC -O2 -Wall -o $out/bin/pole-frames ${../native/pole-frames.c} -lxcb -lxcb-present
  ''
