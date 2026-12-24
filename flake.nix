{
  description = "Pole, a desktop shell for Niri";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { self, nixpkgs }:
    let
      forAllSystems =
        f:
        nixpkgs.lib.genAttrs [ "x86_64-linux" "aarch64-linux" ] (
          system: f nixpkgs.legacyPackages.${system}
        );
    in
    {
      packages = forAllSystems (pkgs: rec {
        pole = pkgs.callPackage ./nix/package.nix { };
        default = pole;
      });

      overlays.default = final: _prev: {
        pole = final.callPackage ./nix/package.nix { };
      };

      nixosModules.default = import ./nix/nixos-module.nix self;

      # it starts two virtual machines
      checks.x86_64-linux.module = nixpkgs.legacyPackages.x86_64-linux.testers.runNixOSTest (
        import ./nix/test.nix self
      );

      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShellNoCC {
          packages = [
            pkgs.quickshell
            pkgs.kdePackages.qtdeclarative # qmllint, qmlformat, qmlls
            pkgs.nodejs # tools/gen-livery-qml
            pkgs.shellcheck
            (pkgs.callPackage ./nix/frames.nix { }) # the FPS over a game
            (pkgs.callPackage ./nix/mod.nix { }) # a tap of Mod
            pkgs.nixfmt
          ];
          # org.kde.pipewire, Qt Multimedia and WebP, as in the package
          NIXPKGS_QT6_QML_IMPORT_PATH = "${pkgs.kdePackages.kpipewire}/lib/qt-6/qml:${pkgs.kdePackages.qtmultimedia}/lib/qt-6/qml";
          QT_PLUGIN_PATH = "${pkgs.kdePackages.qtimageformats}/lib/qt-6/plugins";
        };
      });

      formatter = forAllSystems (pkgs: pkgs.nixfmt);
    };
}
