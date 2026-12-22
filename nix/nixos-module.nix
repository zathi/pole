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

    autostart = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = ''
        Start Pole with the graphical session. Without it, `pole.service` is
        there and only runs when asked: `systemctl --user start pole`.
      '';
    };
  };

  # polkit and the portals come from programs.niri. Pole's own polkit agent and
  # portal backend are added here in Phase 11. Here is only what a package cannot
  # bring: a helper with a permission, and a system service.
  config = lib.mkIf cfg.enable {
    environment.systemPackages = [ cfg.package ];

    programs.gpu-screen-recorder.enable = lib.mkDefault true;
    services.upower.enable = lib.mkDefault true;

    systemd.packages = [ cfg.package ];
    systemd.user.services.pole = lib.mkIf cfg.autostart {
      wantedBy = [ "graphical-session.target" ];
      # the session's own PATH, for the apps Pole opens, not NixOS's short one
      enableDefaultPath = false;
    };
  };
}
