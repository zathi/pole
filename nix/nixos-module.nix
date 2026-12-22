self:
{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.programs.pole;
in
{
  options.programs.pole = {
    enable = lib.mkEnableOption "Pole, a desktop shell for Niri";

    package = lib.mkOption {
      type = lib.types.package;
      default = self.packages.${pkgs.stdenv.hostPlatform.system}.default;
      defaultText = lib.literalExpression "pole.packages.\${system}.default";
      description = "The Pole package to use.";
    };
  };

  # polkit and the portals come from programs.niri. Pole's own polkit agent and
  # portal backend are added here in Phase 11.
  config = lib.mkIf cfg.enable {
    environment.systemPackages = [ cfg.package ];
    fonts.packages = [ pkgs.geist-font ];

    systemd.packages = [ cfg.package ];
    systemd.user.services.pole.wantedBy = [ "graphical-session.target" ];
  };
}
