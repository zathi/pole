import QtQuick
import Quickshell
import qs
import qs.kit
import qs.config
import qs.settings

// The profile in force, and the others under it: pick one to use it, pick it again to
// stop, or go to what it changes and when it comes on.
Control {
    id: root

    property bool compact: false
    property string page
    readonly property bool opened: list.visible

    signal edited(string name)

    // how much it changes, and when it comes
    function changes(name: string): string {
        const n = Object.keys(Config.profileSet(name)).length;
        return n === 0 ? "Changes nothing yet" : n === 1 ? "1 change" : `${n} changes`;
    }
    function comes(name: string): string {
        const w = Profiles.when(name);
        return Profiles.minutes(w.from) >= 0 && Profiles.minutes(w.to) >= 0 ? `Comes on after ${w.from}` : w.screen ? `Comes on with ${w.screen}`
            : w.network ? "Comes on with its network" : w.power === "saver" ? "Comes on with power saver" : w.power === "battery" ? "Comes on with the battery"
            : w.full === "game" ? "Comes on in a full screen game" : w.full ? "Comes on in full screen" : "Only when you pick it";
    }

    height: compact ? Spec.menuPicture : Spec.menuProfile
    radius: Livery.radiusControlL
    Accessible.role: Accessible.Button
    Accessible.name: `Profile, ${name.text}`
    onClicked: list.visible ? list.close() : list.open()

    Rectangle {
        anchors.fill: parent
        radius: root.radius
        color: root.opened || Profiles.names.includes(root.page) ? root.look.bgHover : root.surface("transparent")
    }
    Rectangle {
        id: picture
        x: root.compact ? 0 : Spec.menuPadding
        anchors.verticalCenter: parent.verticalCenter
        width: Spec.menuPicture
        height: width
        radius: Livery.radiusControl
        color: root.look.bgInverse

        Rectangle {
            x: Spec.menuVisorIn
            y: Spec.menuVisorTop
            width: parent.width - 2 * x
            height: Spec.menuVisor
            radius: height / 2
            color: root.look.textInverse
        }
    }
    Column {
        anchors.left: picture.right
        anchors.leftMargin: Livery.spaceControls
        anchors.right: arrow.left
        anchors.verticalCenter: parent.verticalCenter
        visible: !root.compact

        Label {
            id: name
            type: Livery.typeTitlePointer
            text: Profiles.active === "" ? "No profile" : Pages.capital(Profiles.active)
        }
        Label {
            width: parent.width
            elide: Text.ElideRight
            type: Livery.typeCaptionPointer
            color: root.look.textTertiary
            text: Profiles.active === "" ? "Your own settings" : "Profile · " + root.changes(Profiles.active).toLowerCase()
        }
    }
    Icon {
        id: arrow
        anchors.right: parent.right
        anchors.rightMargin: Spec.menuPadding
        anchors.verticalCenter: parent.verticalCenter
        name: "down"
        color: root.look.textTertiary
        visible: !root.compact
    }
    Tooltip {
        text: root.compact && !root.opened ? name.text : ""
        wanted: root.hovered || root.ringed
    }

    Popover {
        id: list
        around: Spec.profilesRadius
        padding: Spec.profilesPadding
        y: root.height + Spec.bleed

        contentItem: Roving {
            id: roving

            readonly property var rows: [...Profiles.all.map(p => ({ name: p.name, edit: false })), ...Profiles.all.map(p => ({ name: p.name, edit: true }))]

            implicitWidth: Spec.menu - 2 * Spec.menuPadding - 2 * Spec.profilesPadding
            implicitHeight: column.height
            count: rows.length
            horizontal: false
            vertical: true
            focus: true
            onPicked: i => choose(rows[i])

            function choose(row: var): void {
                list.close();
                if (row.edit)
                    root.edited(row.name);
                else
                    Profiles.active === row.name ? Profiles.stop() : Profiles.use(row.name);
            }

            Column {
                id: column
                width: parent.width

                Repeater {
                    model: roving.rows

                    Column {
                        id: slot

                        required property int index
                        required property var modelData
                        readonly property bool on: !modelData.edit && Profiles.active === modelData.name

                        width: column.width

                        Item {
                            width: parent.width
                            height: Spec.menuLine
                            visible: slot.modelData.edit && !roving.rows[slot.index - 1].edit

                            Rectangle {
                                anchors.centerIn: parent
                                width: parent.width - 2 * Spec.menuRow
                                height: Spec.line
                                color: root.look.lineSubtle
                            }
                        }
                        Control {
                            id: item
                            width: parent.width
                            height: slot.modelData.edit ? Livery.sizeHeightDefault : Spec.menuHit
                            focusItem: roving
                            focused: roving.ringed && slot.index === roving.index
                            Accessible.role: Accessible.MenuItem
                            Accessible.name: `${title.text}, ${more.text}`
                            Accessible.checked: slot.on
                            onClicked: roving.choose(slot.modelData)

                            Rectangle {
                                anchors.fill: parent
                                radius: item.radius
                                color: item.surface("transparent")
                            }
                            Icon {
                                x: Spec.menuRow
                                anchors.verticalCenter: parent.verticalCenter
                                name: "done"
                                visible: slot.on
                            }
                            Column {
                                x: 2 * Spec.menuRow + Spec.menuIcon
                                width: parent.width - x - Spec.menuRow
                                anchors.verticalCenter: parent.verticalCenter

                                Label {
                                    id: title
                                    font.weight: Livery.typeTitlePointer.weight
                                    text: (slot.modelData.edit ? "Edit " : "") + Pages.capital(slot.modelData.name)
                                }
                                Label {
                                    id: more
                                    width: parent.width
                                    elide: Text.ElideRight
                                    type: Livery.typeCaptionPointer
                                    color: root.look.textTertiary
                                    text: slot.modelData.edit ? "" : slot.on ? root.changes(slot.modelData.name) + ", pick it to stop" : root.comes(slot.modelData.name)
                                    visible: text !== ""
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
