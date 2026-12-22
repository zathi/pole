# The login

Pole's login screen, on greetd. It is the lock's screen with an account and a session to choose. It is off until you turn it on, and it takes the place of the login manager you have.

## Turning it on (NixOS)

```nix
services.displayManager.sddm.enable = false; # or gdm, or lightdm: only one can be there
programs.niri.enable = true;
programs.pole = {
  enable = true;
  greeter.enable = true;
};
```

Use `sudo nixos-rebuild boot` and restart, not `switch`: a login manager that changes under a running session can end it. Before that, know the way back below.

The keyboard is the one of `services.xserver.xkb`. For outputs and anything else of this computer, `programs.pole.greeter.extraConfig` takes lines of niri's configuration.

## If you cannot get in

1. Press Ctrl+Alt+F2. There is a plain text login there, which does not depend on Pole. Sign in with your name and password.
2. Read what happened: `journalctl -b -t pole-greeter -u greetd`.
3. Go back to the system from before: `sudo nixos-rebuild boot --rollback`, then `systemctl reboot`.

If the screen stays black and Ctrl+Alt+F2 does nothing, restart and choose the previous generation in the boot menu.

A login that crashes comes back by itself.

## Keys

| Key | Does |
|---|---|
| ↵ | signs in |
| ← → | another account, when there are several |
| Tab | another session, when there are several |
| Shift+Tab | the power button |

## How your wallpaper gets there

The login runs before you, as the user `greeter`, and cannot read your home folder. Nothing opens it. It goes the other way: the module makes `/var/cache/pole-greeter/<you>`, a folder that only you can write to, and your Pole leaves there

- `wallpaper.png`, a small copy (480 px on its short side), without its name or metadata;
- `look.json`, the theme and the size of the island.

The other accounts of the computer can read those two files. A new account, or one that has not used Pole yet, gets the plain dark ground.

`/var/lib/pole-greeter/last.json` keeps who signed in last and to which session. Passwords go from the field to greetd, in memory, and are written nowhere.

## Trying it

`shell/greeter/test.nix` runs all of it in a virtual machine with invented people. Never try it on your own login first.
