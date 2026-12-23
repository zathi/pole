pragma Singleton

import Quickshell
import qs.config

// What Settings changes. The defaults are in Config.
Singleton {
    // Island & bar
    readonly property string shape: Config.now.islandShape // auto, island, notch
    readonly property bool reserves: Config.now.topStrip === "reserve" // keeps windows below the top strip
    readonly property bool returnsOver: Config.now.topReturns === "over" // hidden, it comes back over the windows; false pushes them down
    readonly property int closeAfter: Config.now.closeAfter * 1000
    readonly property int breakEvery: Config.now.breakReminder * 3600000 // 0 is off
    readonly property list<string> games: Config.now.games // app ids that are games too
    function game(app: string): bool {
        return /^(steam_app_.+|gamescope)$/.test(app) || games.includes(app);
    }
    // the kinds that show, the most important first
    readonly property var moments: {
        const known = Config.all.momentOrder.is;
        const order = Config.now.momentOrder.filter((k, i, all) => known.includes(k) && all.indexOf(k) === i);
        return [...order, ...known.filter(k => !order.includes(k))].filter(k => !Config.now.momentsOff.includes(k));
    }
    readonly property int openAfter: Config.now.openAfter * 1000 // the pointer still; 0 is only by a click
    readonly property string page: Config.now.islandPage // space, music, calendar or last
    readonly property int levelFor: Config.now.levelFor * 1000
    readonly property bool clean: Config.now.islandClean // it only shows what you open; the rest goes beside it
    readonly property bool on: Config.now.island // off, it only brings what you open
    // the island is off and the Mod panel is on: what the island would say goes on a card
    // in the corner of the screen instead (center/Corner.qml)
    readonly property bool corner: !on && Config.now.modPanel
    readonly property bool speaks: on || corner
    readonly property list<string> off: on ? Config.now.islandOff : Quickshell.screens.map(s => s.name) // screens where it does not rest
    readonly property bool followSaver: Config.now.followPowerSaver // power saver also stops the animations
}
