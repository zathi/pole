# The login in a virtual machine, with invented people and passwords:
#   nix build --impure -f shell/greeter/test.nix -o /some/folder/login && ls /some/folder/login
# It signs in, out, with a wrong password, as someone else, and kills the login.
let
  flake = builtins.getFlake "git+file://${toString ../..}";
  pkgs = flake.inputs.nixpkgs.legacyPackages.${builtins.currentSystem};
  pole = flake.packages.${builtins.currentSystem}.default.overrideAttrs (old: {
    # until nix/package.nix has it
    postFixup = (old.postFixup or "") + ''
      [ -e $out/bin/pole-greeter ] || {
        sed 's#\.pole-wrapped#.pole-greeter-wrapped#' $out/bin/pole > $out/bin/pole-greeter
        printf '#!${pkgs.runtimeShell}\nexec ${pkgs.runtimeShell} %s "$@"\n' \
          $out/share/pole/shell/greeter/start.sh > $out/bin/.pole-greeter-wrapped
        chmod +x $out/bin/pole-greeter $out/bin/.pole-greeter-wrapped
      }
    '';
  });
  # The machine has no graphics card, and niri refuses to draw without one.
  niri = pkgs.niri.overrideAttrs (old: {
    pname = "niri-test";
    doCheck = false;
    postPatch = (old.postPatch or "") + ''
      substituteInPlace src/backend/tty.rs --replace-fail '!egl_device.is_software()' 'true'
    '';
  });
  drawing = ''
    debug { render-drm-device "/dev/dri/card0"; }
  '';
  picture = pkgs.runCommand "picture" { nativeBuildInputs = [ pkgs.imagemagick ]; } ''
    mkdir $out
    magick -size 1920x1080 gradient:'#1d5fa8-#e0a13a' -fill '#a8324a' -draw 'circle 1300,600 1300,250' $out/one.png
  '';
in
pkgs.testers.runNixOSTest {
  name = "pole-login";
  nodes.machine =
    { pkgs, ... }:
    {
      imports = [
        flake.nixosModules.default
        ./nixos.nix
      ];
      programs.niri = {
        enable = true;
        package = niri;
      };
      programs.sway.enable = true; # a second session to choose
      programs.pole = {
        enable = true;
        package = pole;
        autostart = true;
        greeter = {
          enable = true;
          extraConfig = drawing;
        };
      };
      environment.etc."niri/config.kdl".text = drawing + ''
        hotkey-overlay { skip-at-startup; }
      '';
      users.users.ana = {
        isNormalUser = true;
        password = "gravel";
      };
      users.users.rui = {
        isNormalUser = true;
        password = "chicane";
      };
      systemd.tmpfiles.rules = [
        "d /home/ana/Pictures 0755 ana users -"
        "L+ /home/ana/Pictures/wallpapers - - - - ${picture}"
      ];
      hardware.graphics.enable = true;
      virtualisation = {
        memorySize = 4096;
        cores = 4;
        resolution = {
          x = 1920;
          y = 1080;
        };
        qemu.options = [ "-vga none -device VGA,xres=1920,yres=1080,vgamem_mb=32" ];
      };
    };
  testScript = ''
    def login_is_up():
        machine.wait_until_succeeds("pgrep -u greeter quickshell", timeout=120)
        machine.sleep(12)

    def sign_in(password):
        machine.send_chars(password, delay=0.05)
        machine.send_key("ret")

    machine.start()
    machine.wait_for_unit("greetd.service")
    try:
        login_is_up()
        machine.screenshot("1-first")
        sign_in("wrongone")
        machine.sleep(1)
        machine.screenshot("2-lamps")
        machine.sleep(3)
        machine.screenshot("3-wrong")
        machine.succeed("pgrep -u greeter quickshell")
        machine.fail("pgrep -u ana niri")
        sign_in("gravel")
        machine.wait_until_succeeds("pgrep -u ana -x niri", timeout=25)
        machine.wait_until_fails("pgrep -u greeter niri", timeout=30)
        machine.wait_until_succeeds("test -s /var/cache/pole-greeter/ana/wallpaper.png", timeout=25)
        machine.sleep(10)
        machine.screenshot("4-session")
        print(machine.succeed("cat /var/cache/pole-greeter/ana/look.json; ls -la /var/cache/pole-greeter/ana /var/lib/pole-greeter; cat /var/lib/pole-greeter/last.json; stat -c '%a %U' /home/ana"))
        machine.fail("sudo -u greeter ls /home/ana")
        machine.succeed("pkill -u ana -x niri")
        login_is_up()
        machine.screenshot("5-again")
        machine.send_key("right")
        machine.send_key("tab")
        machine.sleep(2)
        machine.screenshot("6-other")
        machine.succeed("pkill -9 -u greeter quickshell")
        login_is_up()
        machine.screenshot("7-after-a-crash")
        machine.send_key("right")
        machine.sleep(1)
        sign_in("chicane")
        machine.wait_until_succeeds("pgrep -u rui -x niri", timeout=25)
        machine.fail("journalctl -b | grep -E 'gravel|chicane|wrongone'")
        machine.fail("grep -rE 'gravel|chicane|wrongone' /var/lib/pole-greeter /var/cache/pole-greeter")
        machine.send_key("ctrl-alt-f2")
        machine.sleep(3)
        machine.screenshot("8-tty")
    finally:
        print(machine.execute("journalctl -b -t pole-greeter -t greetd --no-pager | tail -80; ls -la /dev/dri; ps aux | grep -E 'niri|quickshell' | head")[1])
        machine.screenshot("9-end")
  '';
}
