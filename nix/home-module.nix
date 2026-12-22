{ config, lib, ... }:

let
  parts = "${config.xdg.configHome}/pole/niri";
in
{
  options.programs.pole.enable = lib.mkEnableOption "Pole's include lines in the Niri config";

  # Only the two lines. Pole writes the parts itself, never home-manager.
  config = lib.mkIf config.programs.pole.enable {
    wayland.windowManager.niri.extraConfig = lib.mkMerge [
      # First: for outputs, the first block wins.
      (lib.mkBefore ''include "${parts}/outputs.kdl" optional=true'')
      # Last: for binds, layout and input, the later one wins.
      (lib.mkAfter ''include "${parts}/niri.kdl" optional=true'')
    ];
  };
}
