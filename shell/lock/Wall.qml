pragma Singleton

import QtQuick
import Quickshell
import qs
import qs.lock

// What is behind the lock: the wallpaper of the moment, loaded before it is needed,
// and how dark it has to be for the text on it to be read.
Singleton {
    id: root

    property string path: Shared.lockWallpaper || Shared.wallpaper // the greeter has its own
    readonly property string source: path === "" ? "" : "file://" + path.split("/").map(encodeURIComponent).join("/")

    // The faintest text straight on it is the refusal's. As much veil as its contrast
    // asks for over the brightest part, and never less than livery's scrim. Until the
    // colours are known, as if the picture were white.
    readonly property real veil: {
        const most = grey((light(Dark.textDanger) + 0.05) / Spec.contrast - 0.05);
        const ground = grey(light(Dark.bgGround));
        const brightest = colours.colors.length > 0 ? Math.max(...colours.colors.map(c => grey(light(c)))) : 1;
        return Math.max(Spec.veil, brightest > most ? (brightest - most) / (brightest - ground) : 0);
    }

    // relative luminance, and the grey that has it
    function light(c: color): real {
        const linear = v => v <= 0.04045 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4);
        return 0.2126 * linear(c.r) + 0.7152 * linear(c.g) + 0.0722 * linear(c.b);
    }
    function grey(l: real): real {
        return l <= 0.0031308 ? 12.92 * Math.max(0, l) : 1.055 * Math.pow(l, 1 / 2.4) - 0.055;
    }

    // called once at the start: a singleton is not there until something asks
    function look(): void {}

    Picture {}
    ColorQuantizer {
        id: colours
        source: root.source
        depth: Spec.colours
        rescaleSize: Spec.sample
    }
}
