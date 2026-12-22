# Pole's login screen on greetd, for the NixOS module (nix/nixos-module.nix imports
# it). Off by default: it takes the place of the login manager there is.
{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.programs.pole.greeter;
  pole = config.programs.pole.package;
  xkb = config.services.xserver.xkb;
  looks = "/var/cache/pole-greeter";
  state = "/var/lib/pole-greeter";
  people = lib.filterAttrs (_: user: user.isNormalUser) config.users.users;
in
{
  options.programs.pole.greeter = {
    enable = lib.mkEnableOption "Pole's login screen, on greetd";

    extraConfig = lib.mkOption {
      type = lib.types.lines;
      default = "";
      example = ''output "DP-1" { mode "2560x1440@165"; }'';
      description = "Lines for the niri that shows the login, such as its outputs.";
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion =
          !(
            config.services.displayManager.sddm.enable
            || config.services.displayManager.gdm.enable
            || config.services.xserver.displayManager.lightdm.enable
          );
        message = "programs.pole.greeter replaces the login manager: turn off sddm, gdm or lightdm first.";
      }
    ];

    services.greetd = {
      enable = true;
      settings.default_session = {
        user = "greeter";
        command = "${pkgs.writeShellScript "pole-greeter" ''
          export PATH=${
            lib.makeBinPath [
              config.programs.niri.package
              pkgs.bash
            ]
          }:$PATH
          # greeter has no home folder to keep caches in
          export XDG_CACHE_HOME=${state}/cache XDG_STATE_HOME=${state}/state
          export POLE_LOOKS=${looks} POLE_GREETER_STATE=${state}
          export POLE_SESSIONS=${config.services.displayManager.sessionData.desktops}/share/wayland-sessions
          exec ${pole}/bin/pole-greeter
        ''}";
      };
    };

    environment.etc."pole-greeter/niri.kdl".text = ''
      input {
        keyboard {
          numlock
          xkb {
            layout "${xkb.layout}"
            variant "${xkb.variant}"
            options "${xkb.options}"
          }
        }
      }
      ${cfg.extraConfig}
    '';

    # Each person's Pole leaves its look in a folder that only they write to. The
    # login reads it there, and no home folder is opened to it.
    systemd.tmpfiles.rules = [
      "d ${state} 0700 greeter greeter -"
      "d ${looks} 0755 root root -"
    ]
    ++ lib.mapAttrsToList (name: user: "d ${looks}/${name} 0755 ${name} ${user.group} -") people;
  };
}
