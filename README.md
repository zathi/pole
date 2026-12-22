# Pole

A desktop shell for [Niri](https://github.com/niri-wm/niri), written in Quickshell (QML) and built on [livery](https://github.com/zathi/livery).

## Develop

```sh
nix develop "path:$PWD" -c ./bin/pole
```

This runs `shell/` straight from the repo and reloads it on every save. With Quickshell already installed, `./bin/pole` is enough.

```sh
./bin/pole ipc show        # targets and their calls
./bin/pole ipc test ping   # answers "pong"
./bin/pole ipc gallery toggle        # every part of the kit; `gallery theme light`, `gallery reduced true`
tools/gen-livery-qml                 # after moving design/livery: rewrites shell/Livery.qml (needs node)
```

Clone with `--recurse-submodules`. The repo uses SHA-256 git objects, as livery does, and Nix cannot read those through git: always write `path:$PWD`, never `.`.

## Layout

| Path | Holds |
|---|---|
| `shell/` | The QML. `Livery.qml` is generated, `kit/` is livery in QML, `gallery/` shows it |
| `bin/pole` | The command: runs the shell, forwards `pole ipc` |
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
  url = "path:/path/to/pole";
  inputs.nixpkgs.follows = "nixpkgs";
};
```

- `inputs.pole.nixosModules.default` with `programs.pole.enable = true`: the package, the Geist fonts and `pole.service`, started with the graphical session.
- `inputs.pole.homeModules.default` with `programs.pole.enable = true`: the two include lines in the Niri config. It needs home-manager's `wayland.windowManager.niri`.
