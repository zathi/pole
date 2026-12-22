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
  imports = [ ../shell/greeter/nixos.nix ]; # programs.pole.greeter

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

    polkitAgent = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = ''
        Let Pole ask for the administrator password. A session has one program
        for that, so turn any other off, such as `security.soteria.enable`.
        While Pole is not running, nothing asks.
      '';
    };

    screenSharing = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = ''
        Let Pole ask which screen or window an app may share, in place of
        GNOME's window. While Pole is not running, sharing is refused.
      '';
    };
  };

  # polkit and the portals come from programs.niri. Here is only what a package
  # cannot bring: a helper with a permission, a system service, and the two places
  # in the session that only one program can have.
  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = !(cfg.polkitAgent && (config.security.soteria.enable or false));
        message = "programs.pole.polkitAgent and security.soteria.enable both ask for the administrator password. Turn one of them off.";
      }
    ];

    environment.systemPackages = [ cfg.package ];

    programs.gpu-screen-recorder.enable = lib.mkDefault true;
    services.upower.enable = lib.mkDefault true;

    # shell/dialogs/Dialogs.qml looks for it
    environment.etc."pole/polkit-agent" = lib.mkIf cfg.polkitAgent { text = ""; };
    security.polkit.enable = lib.mkIf cfg.polkitAgent true;

    xdg.portal = lib.mkIf cfg.screenSharing {
      enable = true;
      extraPortals = [ cfg.package.dialogs ];
      config.niri = {
        "org.freedesktop.impl.portal.ScreenCast" = "pole";
        # what programs.niri says, for a Niri that comes from elsewhere
        default = lib.mkDefault [
          "gnome"
          "gtk"
        ];
        "org.freedesktop.impl.portal.Access" = lib.mkDefault "gtk";
        "org.freedesktop.impl.portal.Notification" = lib.mkDefault "gtk";
        "org.freedesktop.impl.portal.Secret" = lib.mkDefault "gnome-keyring";
      };
    };

    systemd.packages = [ cfg.package ];
    systemd.user.services.pole = lib.mkIf cfg.autostart {
      wantedBy = [ "graphical-session.target" ];
      # the session's own PATH, for the apps Pole opens, not NixOS's short one
      enableDefaultPath = false;
    };
  };
}
