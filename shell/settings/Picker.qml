import QtQuick
import qs
import qs.kit
import qs.config
import qs.settings

// The values of one setting as thumbnails, one tab stop. The arrows move and pick.
FocusScope {
    id: root

    property string at: "top" // see Cards.qml
    required property string name // the setting
    required property var model // { value, title, text }
    required property Component picture // drawn in each; it is given `entry`
    property int across: lying > 0 ? 1 : model.length
    property real lying: 0 // one under the other, with the words beside a picture this wide
    property real tall: Spec.thumbShape
    readonly property var value: direct ? Config.now[name] : Draft.base[name]
    readonly property var over: Draft.profileSet(Config.profile)[name] // the profile in force has its own

    property bool inside: false // of a card
    property bool direct: false // for good at once, as in the first run

    signal picked // Enter

    function choose(value: var): void {
        if (direct)
            return Config.set(name, value);
        Draft.put({ [name]: value });
        Draft.show(name, "");
    }

    width: parent?.width ?? 0
    implicitHeight: list.height + (note.visible ? note.height + Livery.spaceIconLabel : 0)

    Roving {
        id: list

        readonly property int current: root.model.findIndex(m => m.value === root.value)

        function choose(i: int): void {
            index = i;
            root.choose(root.model[i].value);
        }

        width: parent.width
        height: grid.height
        focus: true
        count: root.model.length
        ticks: true
        vertical: root.lying > 0
        onCurrentChanged: index = Math.max(0, current)
        onMoved: i => choose(i)
        onTicked: i => choose(i)
        onPicked: root.picked()

        Grid {
            id: grid

            // all as tall as the one with the most to say
            property real highest: 0

            function measure(): void {
                let most = 0;
                for (let i = 0; i < each.count; i++)
                    most = Math.max(most, each.itemAt(i)?.implicitHeight ?? 0);
                highest = most;
            }

            columns: root.across
            spacing: Spec.margin

            Repeater {
                id: each
                model: root.model

                Thumb {
                    id: thumb

                    required property int index
                    required property var modelData

                    width: (list.width - (root.across - 1) * grid.spacing) / root.across
                    height: grid.highest
                    onImplicitHeightChanged: Qt.callLater(grid.measure)
                    Component.onCompleted: Qt.callLater(grid.measure)
                    tall: root.tall
                    inside: root.inside
                    lying: root.lying
                    title: modelData.title
                    text: modelData.text ?? ""
                    chosen: index === list.current
                    focusItem: list
                    focused: list.ringed && index === list.index
                    onClicked: list.choose(index)

                    Loader {
                        anchors.fill: parent
                        sourceComponent: root.picture
                        onLoaded: item.entry = thumb.modelData
                    }
                }
            }
        }
    }
    Label {
        id: note
        x: Livery.spacePanel
        anchors.bottom: parent.bottom
        type: Livery.typeCaptionPointer
        color: look.textTertiary
        text: root.direct || root.over === undefined ? "" : `${Pages.capital(Config.profile)} has its own: ${Pages.say(root.name, root.over)}. This is for the rest of the time`
        visible: text !== ""
    }
}
