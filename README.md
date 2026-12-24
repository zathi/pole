# Pole

A desktop shell for [Niri](https://github.com/niri-wm/niri) on NixOS. It starts as a launcher and a panel that a tap of Mod opens. An island, a dock and the small things around them are there when you turn them on. Written in [Quickshell](https://quickshell.org) and built on [livery](https://github.com/zathi/livery).

![The desktop with everything turned on: the island at the top, the workspace map, the dock and the background apps along the bottom](docs/img/desktop.png)

**Pole has not had its launch yet.** It works day to day, but parts are missing and things still change. See [what is missing](#what-is-missing) and [what changed](CHANGELOG.md).

- [What it does](#what-it-does)
- [What is missing](#what-is-missing)
- [Install](#install)
- [Commands](#commands)
- [Your files](#your-files)
- [Develop](#develop)
- [Credits](#credits)
- [License](#license)

## What it does

### The launcher

![The launcher with a search for clock: one open window and one file](docs/img/launcher.png)

One field for apps, open windows, files, settings and actions, in the middle of the screen. `=` calculates, `>` lists actions, `/` searches files and `@` searches windows. The clipboard history has the same shape.

With the panel, it is all there is at first. The rest is a switch in settings, which the launcher finds.

### The panel

A tap of Mod opens it in the middle of the screen: the time, what is playing, notifications, sound, network and Bluetooth, in one of three layouts. Start typing and it becomes the launcher. While the island is off, notifications and the volume show on a card in the bottom right corner.

With it on, apps no longer notice Mod pressed on its own. Turn it off in Settings, Panel.

### The island

Off until you turn it on.

![The open island: date, clock, the day as a ruler, the next event and four actions](docs/img/island.png)

The time, in a pill at the top of the screen. Rest the pointer there, or open it with a key, and it grows into three pages: your space, now playing and calendar. Notifications, volume, brightness and a running recording show up in it and leave by themselves.

![The now playing page: cover, title, progress and controls](docs/img/music.png)

### The shelf

Off until you turn it on.

![The dock with live previews of three terminal windows above it](docs/img/dock.png)

Your pinned and open apps. Rest on one with two or more windows to see them live. To its left is a map of the workspaces with their windows; to its right, the apps running in the background.

### Screenshots and recording

![The screenshot tool with a region selected and its bar at the bottom](docs/img/screenshot.png)

A region, a window or the whole screen, as a picture or a video, copied or saved.

### The lock screen

![The lock screen: a large clock, the date and the password field](docs/img/lock.png)

The clock, the date, what is playing and the password. It locks when you ask; locking by itself is a switch, off at first.

### And also

| Part | What it does |
|---|---|
| Wallpaper | One image from a folder, changed from the launcher or with a command |
| Calendar | Reads `.ics` files on this computer, nothing online |
| Sounds | Short ones when something changes, in three styles; silent in a game, while recording and in Quiet |
| Lyrics | Shown when an `.lrc` file sits beside the track |
| Settings | The look, the island, the shelf, sound, network and more; a change shows before it saves |
| System dialogs | The administrator password, Bluetooth pairing and what to share, each [turned on](INSTALLATION.md#password-prompts) by you |
| Login | A login screen of its own, [off at first](INSTALLATION.md#login-screen) |
| Look | livery's themes, dark at first, with the Geist fonts included |

## What is missing

- **Signs without the island.** With it off, nothing shows that the screen is being recorded or shared. The volume as it changes shows only with the panel on.
- **Settings of Niri.** What you pick for displays, windows, keyboard and keybinds is saved, but Niri does not use it yet.
- **Desktop widgets** and a page for Spotify.

## Install

Pole needs NixOS with flakes, and Niri. The short version:

```nix
inputs.pole = {
  url = "github:zathi/pole";
  inputs.nixpkgs.follows = "nixpkgs";
};
```

Then import `inputs.pole.nixosModules.default` and set `programs.pole.enable = true;`.

Tap Mod and the panel opens. Pole takes no other key by itself, so give the launcher one in the `binds` block of your Niri config:

```kdl
Mod+Space { spawn "pole" "call" "launcher" "toggle"; }
```

The whole guide, with the other shortcuts, updates and removal, is in [INSTALLATION.md](INSTALLATION.md).

## Commands

Everything can be opened from a key or a script with `pole call`.

| Command | What it does |
|---|---|
| `pole` | Runs the shell |
| `pole call launcher toggle` | Launcher |
| `pole call clipboard toggle` | Clipboard history |
| `pole call screenshot` | Screenshot tool |
| `pole call screenshot record` | The same tool, on video |
| `pole call settings open` | Settings |
| `pole call island open space` | Island: your space; also `music` and `calendar` |
| `pole call volume up` | Volume; also `down` and `mute` |
| `pole call brightness up` | Brightness; also `down` |
| `pole call wallpaper next` | Wallpaper; also `previous`, `list` and `set <name>` |
| `pole call lock` | Locks the screen |
| `pole call show` | Lists everything there is to call |
| `pole --version` | The version |

## Your files

| Path | Holds |
|---|---|
| `~/Pictures/wallpapers` | The wallpapers to choose from (`.png`, `.jpg`); you put them there |
| `~/.local/share/pole/calendars` | Your `.ics` files; you put them there |
| `~/.config/pole` | What you pinned and the wallpaper you chose |
| `~/.local/state/pole` | What Pole remembers, such as the clipboard history |

Pole never edits your Niri config.

## Develop

```sh
git clone --recurse-submodules https://github.com/zathi/pole
cd pole
nix develop -c ./bin/pole
```

This runs `shell/` straight from the folder and reloads it on every save. Close any other Pole first: one runs at a time.

| Path | Holds |
|---|---|
| `shell/` | The QML. `Livery.qml` is generated, `kit/` is livery in QML, `gallery/` shows it |
| `bin/pole` | The command |
| `nix/` | Package, NixOS module, home-manager module |
| `share/` | `pole.service` and the Niri parts |
| `design/livery` | livery, as a submodule; `tools/gen-livery-qml` turns it into QML |
| `tools/` | Generators |
| `docs/img/` | The pictures of this page |

`pole call gallery toggle` opens every part of the kit in one window.

## Credits

- Built on [livery](https://github.com/zathi/livery).
- Runs on [Quickshell](https://quickshell.org) and [Niri](https://github.com/niri-wm/niri).
- Some glyphs are redrawn from [Lucide](https://lucide.dev) (ISC). See [THIRD-PARTY.md](THIRD-PARTY.md).
- The pictures here use a made-up user, calendar and song, and a wallpaper drawn for them.

## License

[MIT](LICENSE)
