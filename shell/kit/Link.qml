import QtQuick
import qs

// Words that go somewhere.
Control {
    id: root

    property alias text: label.text
    property alias type: label.type
    property color ink: Livery.textSecondary
    property bool underlined: true // at rest; hover always underlines

    implicitWidth: label.implicitWidth
    implicitHeight: label.implicitHeight
    radius: Spec.crumbRadius
    Accessible.role: Accessible.Link
    Accessible.name: text

    Label {
        id: label
        type: Livery.typeCaptionPointer
        font.underline: root.underlined || root.hovered
        color: root.hovered || root.held || root.ringed ? Livery.textPrimary : root.ink
    }
}
