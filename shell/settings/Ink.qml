pragma Singleton

import Quickshell
import qs
import qs.settings

// The colours of the shell where a banner draws it: the ones its real parts wear.
// They are chosen only here, so that the drawings change with them.
Singleton {
    readonly property string theme: Draft.view.theme in Livery.palettes ? Draft.view.theme : Livery.theme
    readonly property var shell: theme === Livery.theme ? Livery : named(Livery.palettes[theme])

    // a theme that is not the one in force, by the names Livery gives its colours
    function named(palette: var): var {
        const colours = { theme }; // Look asks it
        for (const key in palette)
            colours[key.replace(/[.-](\w)/g, (all, letter) => letter.toUpperCase())] = Qt.color(palette[key]);
        return colours;
    }
}
