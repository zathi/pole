import QtQuick
import qs
import qs.kit
import qs.island

// The words, with the line being sung in chalk and in the middle.
Item {
    EmptyState {
        anchors.centerIn: parent
        text: "no lyrics for this track"
        visible: !Lyrics.available
    }
    ListView {
        anchors.fill: parent
        clip: true
        interactive: false
        model: Lyrics.lines
        currentIndex: Lyrics.current
        preferredHighlightBegin: (height - Spec.lyricRow) / 2
        preferredHighlightEnd: preferredHighlightBegin + Spec.lyricRow
        highlightRangeMode: ListView.StrictlyEnforceRange
        highlightMoveDuration: Motion.morph

        delegate: Words {
            required property var modelData
            required property int index

            width: ListView.view.width
            height: Spec.lyricRow
            elide: Text.ElideRight
            type: Livery.typeSectionPointer
            color: index === Lyrics.current ? Livery.textPrimary : Livery.textTertiary
            text: modelData.text
        }
    }
}
