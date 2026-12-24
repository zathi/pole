import QtQuick
import Quickshell
import qs

// Pages of a list you leave and come back to: the ends and the neighbours, the
// rest folded. Each page is a tab stop.
Column {
    id: root

    readonly property var look: Look.of(QsWindow.window)

    property int pages: 1
    property int current: 1 // from 1
    property string range // "41–60 of 240"
    property int loadingPage: 0

    readonly property var shown: {
        const keep = [...Array(pages)].map((_, i) => i + 1)
            .filter(p => p === 1 || p === pages || Math.abs(p - current) <= 1);
        const out = [];
        for (const p of keep) {
            const last = out.length ? out[out.length - 1] : 0;
            if (p - last === 2)
                out.push(p - 1);
            else if (p - last > 2)
                out.push(0); // folded
            out.push(p);
        }
        return out;
    }

    signal chosen(int page)

    spacing: Spec.dialogGap

    Row {
        spacing: Livery.spaceChip

        Button {
            size: Livery.sizeHeightDense
            icon: "previous"
            iconSize: Spec.iconSmall
            tip: "Previous"
            enabled: root.current > 1
            onClicked: root.chosen(root.current - 1)
        }
        Repeater {
            model: root.shown

            Control {
                id: page

                required property int modelData
                readonly property bool here: modelData === root.current

                implicitWidth: Math.max(implicitHeight, number.implicitWidth + 2 * Spec.keyPadding)
                implicitHeight: Livery.sizeHeightDense
                radius: Livery.radiusControlS
                interactive: modelData > 0
                loading: modelData > 0 && modelData === root.loadingPage
                Accessible.name: "Page " + modelData
                onClicked: root.chosen(modelData)

                Rectangle {
                    anchors.fill: parent
                    radius: page.radius
                    color: page.here ? root.look.bgInverse : page.surface("transparent")
                }
                Label {
                    id: number
                    anchors.centerIn: parent
                    type: Livery.typeLabelPointer
                    font.pixelSize: Spec.monoField * grow
                    font.weight: Spec.partWeight
                    font.letterSpacing: 0
                    color: page.here ? root.look.textInverse : page.modelData === 0 ? root.look.textDisabled
                        : page.hovered || page.held || page.ringed ? root.look.textPrimary : root.look.textSecondary
                    text: page.modelData || "…"
                    visible: !page.loading
                }
                Loading {
                    anchors.centerIn: parent
                    implicitWidth: Spec.icon
                    visible: page.loading
                }
            }
        }
        Button {
            size: Livery.sizeHeightDense
            icon: "next"
            iconSize: Spec.iconSmall
            tip: "Next"
            enabled: root.current < root.pages
            onClicked: root.chosen(root.current + 1)
        }
    }
    Label {
        type: Livery.typeLabelPointer
        font.pixelSize: Spec.monoField * grow
        font.letterSpacing: 0
        color: root.look.textTertiary
        text: root.range
        visible: text !== ""
    }
}
