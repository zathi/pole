# Installing Pole

Pole is a flake for NixOS. It brings everything it runs, fonts included; the few things only the system can provide are listed below.

- [What you need](#what-you-need)
- [Install](#install)
- [Start it](#start-it)
- [Shortcuts](#shortcuts)
- [Password prompts](#password-prompts)
- [Screen sharing](#screen-sharing)
- [Login screen](#login-screen)
- [Wallpaper and calendar](#wallpaper-and-calendar)
- [Update](#update)
- [Uninstall](#uninstall)
- [Known problems](#known-problems)

## What you need

- NixOS with [flakes](https://wiki.nixos.org/wiki/Flakes) enabled, on `x86_64-linux`. The flake also offers `aarch64-linux`, which has not been tried.
- [Niri](https://github.com/niri-wm/niri), for example with `programs.niri.enable = true;`. Pole is made for Niri and does not run on other compositors.
- These services, for the parts that use them. Without one, only its part stays empty.

| Service | NixOS option | Used for |
|---|---|---|
| PipeWire | `services.pipewire.enable` | Volume, window previews, recording |
| NetworkManager | `networking.networkmanager.enable` | Network |
| Bluetooth | `hardware.bluetooth.enable` | Bluetooth devices |
| UPower | `services.upower.enable` | Battery; Pole's module turns it on |

Close any other bar, dock or notification program. Two of them would fight for notifications and for the space at the edges.

## Install

1. Add Pole to the inputs of your `flake.nix`:

   ```nix
   inputs.pole = {
     url = "github:zathi/pole";
     inputs.nixpkgs.follows = "nixpkgs";
   };
   ```

   That follows the newest version. To stay on one, name its tag, such as `github:zathi/pole/v0.0.1-beta`.

2. Import the module and turn it on. `my-computer` stands for the name of your own configuration:

   ```nix
   outputs = { nixpkgs, pole, ... }: {
     nixosConfigurations.my-computer = nixpkgs.lib.nixosSystem {
       modules = [
         ./configuration.nix
         pole.nixosModules.default
         { programs.pole.enable = true; }
       ];
     };
   };
   ```

3. Rebuild:

   ```sh
   sudo nixos-rebuild switch --flake .
   ```

| Option | Default | What it does |
|---|---|---|
| `programs.pole.enable` | `false` | Installs Pole and its service, and turns on UPower and the helper that screen recording needs |
| `programs.pole.autostart` | `false` | Starts Pole with the graphical session |
| `programs.pole.polkitAgent` | `false` | Pole asks for the administrator password; see [Password prompts](#password-prompts) |
| `programs.pole.screenSharing` | `false` | Pole asks what an app may share; see [Screen sharing](#screen-sharing) |
| `programs.pole.greeter.enable` | `false` | Pole's own login screen, in place of the one you have; see [Login screen](#login-screen) |
| `programs.pole.package` | this flake's | The package to use |

Only want the package? It is `pole.packages.<system>.default`, or `pkgs.pole` with `pole.overlays.default`.

## Start it

Try it once by hand, from a terminal inside Niri:

```sh
pole
```

**Nothing shows, and that is right.** Pole stays out of sight until you call it. Tap Mod to open the panel, and start typing for the launcher, which can have a key of its own, as in [Shortcuts](#shortcuts). The rest is off until you turn it on: look for **settings** there, and switch on

- **Island**, for the pill at the top with the time, notifications, volume, music and recordings;
- **Shelf**, for the minimap, the dock and the corner with the clock.

Pole shows your notifications, in the corner of the screen or on the island. A session has only one program for them: if another one, such as mako, is running, it keeps them until you stop it. To leave them to another program, keep the island off, turn the panel off in Settings, Panel, and restart Pole.

Happy with it? Let it start with your session:

```nix
programs.pole.autostart = true;
```

Pole then runs as a service. `systemctl --user restart pole` restarts it, and `journalctl --user -u pole` shows what it says.

Prefer Niri to start it? Leave `autostart` off and add this to your Niri config:

```kdl
spawn-at-startup "pole"
```

Use one or the other, not both.

## Shortcuts

Pole takes no keys by itself, except a tap of Mod for the panel. Add the ones you want to `~/.config/niri/config.kdl`, inside the `binds` block you already have:

```kdl
binds {
    Mod+Space { spawn "pole" "call" "launcher" "toggle"; }
    Mod+V { spawn "pole" "call" "clipboard" "toggle"; }
    Mod+I { spawn "pole" "call" "island" "open" "space"; }
    Mod+Escape { spawn "pole" "call" "lock"; }
    Print { spawn "pole" "call" "screenshot"; }

    XF86AudioRaiseVolume allow-when-locked=true { spawn "pole" "call" "volume" "up"; }
    XF86AudioLowerVolume allow-when-locked=true { spawn "pole" "call" "volume" "down"; }
    XF86AudioMute allow-when-locked=true { spawn "pole" "call" "volume" "mute"; }
    XF86MonBrightnessUp { spawn "pole" "call" "brightness" "up"; }
    XF86MonBrightnessDown { spawn "pole" "call" "brightness" "down"; }
}
```

Niri refuses a key that is bound twice, so remove the old bind of a key you reuse. `pole call show` lists everything you can call.

## Password prompts

Some programs ask for the administrator password through polkit, and something has to show that window. Pole can, in a panel at the top of the screen:

```nix
programs.pole.polkitAgent = true;
```

A session has only one such program. If you use soteria, remove `security.soteria.enable = true;` in the same change: with both on, the rebuild stops and says so. If you start another one yourself, stop starting it. Then log out and in again. `pole call polkit status` answers `pole` when it is Pole that asks.

While Pole is not running nothing asks, and what needs a password is refused. In a terminal `sudo` still works. Prefer a window that does not depend on Pole? Leave the option off and keep soteria.

## Screen sharing

When an app wants to share your screen, a window asks which screen or window it may have. With Niri that window is GNOME's. To have Pole ask instead:

```nix
programs.pole.screenSharing = true;
```

Log out and in again after the rebuild. Pole then asks every time and remembers nothing. While Pole is not running, sharing is refused.

## Login screen

Pole has a login screen that looks like its lock, on greetd:

```nix
programs.pole.greeter.enable = true;
```

It takes the place of the login manager you have, so read [how to turn it on, and the way back](shell/greeter/README.md) before you rebuild.

## Wallpaper and calendar

Put images in `~/Pictures/wallpapers` and choose one:

```sh
pole call wallpaper next
```

To see the wallpaper behind the overview as well, add this to your Niri config:

```kdl
layer-rule {
    match namespace="^pole-wallpaper$"
    place-within-backdrop true
}
```

Calendars are `.ics` files in `~/.local/share/pole/calendars`. Pole only reads them.

## Update

```sh
nix flake update pole
sudo nixos-rebuild switch --flake .
```

Then restart Pole: `systemctl --user restart pole`, or close it and open it again if you start it another way.

## Uninstall

1. Remove the input, the module, the `programs.pole` lines and the shortcuts, then rebuild.
2. Delete what it kept, if you want none of it. This includes your clipboard history and the calendars you put there:

   ```sh
   rm -r ~/.config/pole ~/.local/state/pole ~/.local/share/pole ~/.cache/pole
   ```

## Known problems

- **The island and the dock are gone after an update to 0.5.0.** They are off by default now. Turn them on in settings; your other choices are kept.
- **`pole call` does nothing after an update.** The Pole on the screen is still the old one. Restart it.
- **It does not lock by itself.** Automatic locking is off in this version. Lock with `pole call lock`.
- **Pole stopped while the screen was locked.** The screen stays locked, by design. The service starts Pole again by itself; if you start it another way, switch to a text console, log in, and run `loginctl terminate-user $USER`. This closes everything you had open.
