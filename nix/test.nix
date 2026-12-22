# The NixOS module in a virtual machine, with the two places in the session given to
# Pole and without: `nix build .#checks.x86_64-linux.module`. Niri does not draw
# without a graphics card, so a sway that calls itself niri stands in for it.
self:
{ lib, ... }:
let
  session =
    { pkgs, ... }:
    {
      imports = [ self.nixosModules.default ];
      programs.niri.enable = true;
      programs.pole = {
        enable = true;
        autostart = true;
      };
      services.pipewire.enable = true; # the portal has no screen sharing without it
      hardware.graphics.enable = true;
      fonts.enableDefaultPackages = true;
      environment.systemPackages = [
        pkgs.wtype
        pkgs.grim
      ];
      users.users.driver = {
        isNormalUser = true;
        uid = 1000;
        password = "box box";
        extraGroups = [ "wheel" ];
      };
      services.greetd = {
        enable = true;
        settings.default_session = {
          user = "driver";
          command = pkgs.writeShellScript "session" ''
            export WLR_BACKENDS=headless WLR_LIBINPUT_NO_DEVICES=1 WLR_RENDERER=pixman
            # unwrapped: the wrapper calls the desktop sway, and the portals of niri are left out
            export XDG_CURRENT_DESKTOP=niri QT_QUICK_BACKEND=software
            exec ${pkgs.sway-unwrapped}/bin/sway -c ${pkgs.writeText "sway.conf" ''
              exec systemctl --user import-environment WAYLAND_DISPLAY XDG_CURRENT_DESKTOP QT_QUICK_BACKEND && systemctl --user start stand-in.target
            ''}
          '';
        };
      };
      # something only an administrator may restart
      systemd.services.pit-stop.serviceConfig = {
        Type = "oneshot";
        ExecStart = "${pkgs.coreutils}/bin/true";
      };
      systemd.user.targets.stand-in = {
        bindsTo = [ "graphical-session.target" ];
        wants = [ "graphical-session-pre.target" ];
        after = [ "graphical-session-pre.target" ];
      };
      virtualisation.memorySize = 2048;
    };
in
{
  name = "pole-module";
  nodes = {
    off = session;
    on = {
      imports = [ session ];
      programs.pole.polkitAgent = true;
      programs.pole.screenSharing = true;
    };
  };
  testScript = ''
    import shlex

    def mine(machine, command):
        inner = "export XDG_RUNTIME_DIR=/run/user/1000 DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/1000/bus WAYLAND_DISPLAY=wayland-1; " + command
        return "su driver -s /bin/sh -c " + shlex.quote(inner)

    casts = "busctl --user get-property org.freedesktop.portal.Desktop /org/freedesktop/portal/desktop org.freedesktop.portal.ScreenCast AvailableSourceTypes"

    start_all()
    for machine in [off, on]:
        machine.wait_for_unit("multi-user.target")
        machine.wait_until_succeeds(mine(machine, "systemctl --user is-active pole"), timeout=120)
        machine.wait_until_succeeds(mine(machine, "pole call show"), timeout=60)
        print(machine.succeed(mine(machine, "pole call polkit status")))
        print(machine.succeed("cat /etc/xdg/xdg-desktop-portal/niri-portals.conf"))

    with subtest("off: nothing is taken"):
        assert "polkitAgent is not on" in off.succeed(mine(off, "pole call polkit status"))
        off.fail("test -e /etc/pole/polkit-agent")
        off.fail("grep -q ScreenCast=pole /etc/xdg/xdg-desktop-portal/niri-portals.conf")

    with subtest("on: pole asks, for the password and for the screen"):
        on.wait_until_succeeds(mine(on, "pole call polkit status | grep -x pole"), timeout=30)
        on.succeed("grep -q ScreenCast=pole /etc/xdg/xdg-desktop-portal/niri-portals.conf")
        print(on.wait_until_succeeds(mine(on, casts + " | grep -x 'u 3'"), timeout=60))
        on.succeed(mine(on, "busctl --user status org.freedesktop.impl.portal.desktop.pole | grep pole-portal"))

    with subtest("the wrong password, then the right one"):
        # from the session's own manager: polkit asks nobody for a program outside a session
        ask = "busctl call --allow-interactive-authorization=yes org.freedesktop.systemd1 /org/freedesktop/systemd1 org.freedesktop.systemd1.Manager RestartUnit ss pit-stop.service replace > /tmp/asked 2>&1; echo $? > /tmp/answer"
        on.succeed(mine(on, "systemd-run --user --collect /bin/sh -c " + shlex.quote("PATH=/run/current-system/sw/bin; " + ask)))
        on.sleep(4)
        on.succeed(mine(on, "grim /tmp/asking.png"))
        on.copy_from_machine("/tmp/asking.png")
        on.succeed(mine(on, "wtype wrong -k Return"))
        on.sleep(4)
        on.fail("test -e /tmp/answer")
        on.succeed(mine(on, "grim /tmp/refused.png"))
        on.copy_from_machine("/tmp/refused.png")
        on.succeed(mine(on, "wtype -s 300 -d 60 'box box' -k Return"))
        on.wait_until_succeeds("test -e /tmp/answer", timeout=20)
        print(on.succeed("cat /tmp/asked /tmp/answer"))
        on.succeed("grep -qx 0 /tmp/answer")
  '';
}
