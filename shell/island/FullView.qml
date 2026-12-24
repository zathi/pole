import QtQuick
import qs
import qs.kit
import qs.kit as Kit
import qs.services
import qs.island

// The full island: three tabs, and the page under them. Its height follows the
// page, and the page's words come after the shape.
FocusScope {
    id: root

    property string wanted: "space" // space, music, music/week, music/lyrics, calendar
    property string page: "space" // the one that is here
    property var colours: Livery // Dark while the ground is a cover
    readonly property var tabs: ["space", "music", "calendar"]
    readonly property int tab: Math.max(0, tabs.indexOf(wanted.split("/")[0]))

    signal go(string page)
    signal leave

    onWantedChanged: turn.restart()
    Component.onCompleted: {
        turn.stop();
        page = wanted;
    }

    SequentialAnimation {
        id: turn
        NumberAnimation { target: body; property: "opacity"; to: 0; duration: Motion.delay }
        ScriptAction { script: root.page = root.wanted }
        PauseAnimation { duration: Motion.delay }
        NumberAnimation { target: body; property: "opacity"; to: 1; duration: Motion.fade }
    }

    Keys.onPressed: event => {
        Modality.keys = true;
        if (event.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier))
            return;
        const n = event.key - Qt.Key_1;
        const by = event.key === Qt.Key_Backtab || (event.key === Qt.Key_Tab && event.modifiers & Qt.ShiftModifier) ? tabs.length - 1
            : event.key === Qt.Key_Tab ? 1 : 0;
        if (n >= 0 && n < tabs.length)
            go(tabs[n]);
        else if (by)
            go(tabs[(tab + by) % tabs.length]);
        else if (Actions.offers(Actions.keys[event.key] ?? ""))
            Actions.go(Actions.keys[event.key]);
        else if (!body.item?.key || !body.item.key(event))
            return;
        event.accepted = true;
    }

    Tabs {
        x: Spec.fullPadding - Kit.Spec.fieldPadding // the words line up with the page, not the tab
        y: Spec.tabsTop
        model: ["Your space", "Now playing", "Calendar"]
        current: root.tab
        ink: root.colours === Dark ? Dark.textPrimary : Livery.textSecondary
        activeFocusOnTab: false
        onChosen: i => root.go(root.tabs[i])
    }
    Row {
        anchors.right: parent.right
        anchors.rightMargin: Spec.fullPadding
        y: Spec.tabsTop
        height: Livery.sizeHeightDense
        spacing: Livery.spaceControls

        Segmented {
            onTile: false
            anchors.verticalCenter: parent.verticalCenter
            readonly property var names: ({ "music": "Now", "music/lyrics": "Lyrics", "music/week": "Week" })
            readonly property var pages: ["music"].concat(Lyrics.available ? ["music/lyrics"] : [], ["music/week"])
            model: pages.map(p => names[p])
            current: pages.indexOf(root.wanted)
            onChosen: i => root.go(pages[i])
            visible: root.wanted.startsWith("music/")
        }
        Row {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.wanted === "music" && Players.available

            component Word: Control {
                id: word
                property string text
                implicitWidth: name.implicitWidth + 2 * Kit.Spec.fieldPadding
                implicitHeight: Livery.sizeHeightDense
                radius: Kit.Spec.tabRadius
                Accessible.role: Accessible.Button
                Accessible.name: text

                Rectangle {
                    anchors.fill: parent
                    radius: word.radius
                    color: word.hovered ? Qt.alpha(root.colours.textPrimary, Spec.playGround) : "transparent"
                }
                Words {
                    id: name
                    anchors.centerIn: parent
                    color: root.colours.textPrimary
                    text: word.text
                }
            }

            Word { text: "Lyrics"; visible: Lyrics.available; onClicked: root.go("music/lyrics") }
            Word { text: "Week"; onClicked: root.go("music/week") }
        }
        // a flag that came while this is open waits here
        Point {
            anchors.verticalCenter: parent.verticalCenter
            flag: Moments.list.some(m => Notes.critical(m)) ? root.colours.signalCritical : root.colours.signalAsk
            visible: Moments.list.length > 0
        }
    }

    Loader {
        id: body
        x: Spec.fullPadding
        y: Spec.pageTop
        width: parent.width - 2 * Spec.fullPadding
        height: Spec.fullHeightOf(root.page) - y - Spec.fullPadding
        focus: true
        sourceComponent: root.page === "music" ? music : root.page === "music/week" ? week
            : root.page === "music/lyrics" ? lyrics : root.page === "calendar" ? calendar : space
    }

    Component { id: space; SpacePage {} }
    Component { id: music; MusicPage { colours: root.colours; onGo: page => root.go(page) } }
    Component { id: week; WeekPage {} }
    Component { id: lyrics; LyricsPage {} }
    Component { id: calendar; CalendarPage {} }
}
