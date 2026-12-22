pragma Singleton

import Quickshell

// How much of each screen's corner the paddock takes, in px, by output. A panel
// that is open leaves it free, so one click goes from one panel to another.
Singleton {
    property var sizes: ({})

    function on(output: string): size {
        return sizes[output] ?? Qt.size(0, 0);
    }
    function tell(output: string, size: size): void {
        sizes = Object.assign({}, sizes, { [output]: size });
    }
}
