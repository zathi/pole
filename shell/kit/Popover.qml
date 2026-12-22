import QtQuick
import QtQuick.Templates as T
import qs

// A small panel tied to what opened it, which is its parent. Esc or a click
// outside closes it, and Tab moves on. If it needs a title and two answers, it
// is a Dialog.
T.Popup {
    id: root

    property bool alignRight: false
    property real around: Spec.menuRadius
    readonly property real below: (parent?.height ?? 0) + Spec.anchorGap
    readonly property real room: {
        root.visible; // measure again each time it opens
        const window = parent?.Window.height ?? 0;
        return window - (parent?.mapToItem(null, 0, 0).y ?? 0) - below;
    }

    x: alignRight ? (parent?.width ?? 0) - width : 0
    y: implicitHeight > room && (parent?.mapToItem(null, 0, 0).y ?? 0) > implicitHeight + Spec.anchorGap
        ? -implicitHeight - Spec.anchorGap : below
    z: Livery.layerPopover
    margins: Spec.anchorGap
    padding: Spec.buttonPadding
    implicitWidth: contentWidth + leftPadding + rightPadding
    implicitHeight: contentHeight + topPadding + bottomPadding
    contentWidth: contentItem.implicitWidth
    contentHeight: contentItem.implicitHeight
    focus: true
    // on the release: closing in the middle of a click loses the next ones in niri
    closePolicy: T.Popup.CloseOnEscape | T.Popup.CloseOnReleaseOutsideParent

    background: Surface { radius: root.around }

    enter: Transition { Morph { property: "opacity"; from: 0; to: 1 } }
    exit: Transition { Morph { property: "opacity"; from: 1; to: 0 } }
}
