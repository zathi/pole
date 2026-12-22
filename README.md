# Pole

A desktop shell for [Niri](https://github.com/niri-wm/niri), written in Quickshell (QML) and built on [livery](https://github.com/zathi/livery).

This is a beta: some surfaces are missing (settings, system dialogs, the login screen), and things still change.

## Develop

```sh
nix develop "path:$PWD" -c ./bin/pole
```

This runs `shell/` straight from the repo and reloads it on every save. With Quickshell already installed, `./bin/pole` is enough.

```sh
./bin/pole call show        # targets and their calls
./bin/pole call test ping   # answers "pong"
./bin/pole call gallery toggle        # every part of the kit; `gallery theme light`, `gallery reduced true`
tools/gen-livery-qml                 # after moving design/livery: rewrites shell/Livery.qml (needs node)
```

Clone with `--recurse-submodules`. The repo uses SHA-256 git objects, as livery does, and Nix cannot read those through git: always write `path:$PWD`, never `.`.

## Layout

| Path | Holds |
|---|---|
| `shell/` | The QML. `Livery.qml` is generated, `kit/` is livery in QML, `gallery/` shows it |
| `bin/pole` | The command: runs the shell, forwards `pole call` |
| `nix/` | Package, NixOS module, home-manager module |
| `share/` | `pole.service` and the default Niri parts |
| `design/livery` | livery, pinned as a submodule |
| `tools/` | Generators |
| `templates/` | Colour apps |
| `packaging/arch/` | Arch package |
| `docs/img/` | The pictures of this page |

## Install on NixOS

```nix
inputs.pole = {
  url = "https://github.com/zathi/pole/archive/refs/heads/main.tar.gz"; # or refs/tags/v0.0.1-beta
  inputs.nixpkgs.follows = "nixpkgs";
};
```

Take it as an archive, as above: this repo uses SHA-256 git objects, which Nix reads neither through git nor through `github:`. `nix flake update pole` brings the newest.

To use a version that is not on GitHub, `tools/pack [branch]` writes `pole.tar.gz` from what is committed on that branch, and nothing else. Its address is `file:///path/to/pole/pole.tar.gz`. `path:` would take the whole folder, worktrees and history included.

- `inputs.pole.packages.<system>.pole`, or `pkgs.pole` with `overlays.default`: `pole` with everything it runs, fonts included.
- `inputs.pole.nixosModules.default` with `programs.pole.enable = true`: the package, `pole.service`, UPower and the recorder's helper. `programs.pole.autostart = true` also starts it with the graphical session; it does not by default.
- `inputs.pole.homeModules.default` with `programs.pole.enable = true`: the two include lines in the Niri config. It needs home-manager's `wayland.windowManager.niri`.
