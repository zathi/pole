import QtQuick
import qs
import qs.kit
import qs.kit as Kit
import qs.island as Island
import qs.center

// One card in the corner: a notification, or what Pole itself says. It opens from a light
// on its right side, in the colour of its kind, and goes back into it; what you dismiss is
// torn off instead.
EdgeCard {
    id: root

    property var moment // of island/Moments.qml, or null once it is over
    property var kept // the card stays while it leaves
    property bool paused: false
    property real rise: 0 // of what is under it
    property real risen: 0
    readonly property alias hover: pointer.hovered
    readonly property bool stands: moment !== null && !note.torn // it still has its place

    signal gone() // the screen

    readonly property string kind: kept?.kind ?? ""
    readonly property bool critical: Island.Notes.critical(kept)
    readonly property bool asks: kind === "notification" && Island.Notes.invites(kept?.what ?? null)
    readonly property real needs: kind === "notification" ? note.needs : said.needs

    full: Spec.cardWidth
    height: Math.max(Spec.cardHeight, Math.ceil(needs) + 2 * Spec.cardLeft)
    ring: true
    edge: critical ? Livery.signalCritical : asks ? Livery.signalAsk : Livery.textBody
    // only these two have a colour around them, and it is still
    elevation: {
        const all = Spec.elevation(Livery.theme === "light");
        return !critical && !asks ? all : [
            ...all.map(l => l.blur > 0 ? l : Object.assign({}, l, { color: Qt.alpha(edge, Spec.rim) })),
            { x: 0, y: 0, blur: Spec.glow, spread: 0, color: Qt.alpha(edge, Spec.glowOpacity) }
        ];
    }
    opacity: film.remains
    z: note.torn ? 1 : 0

    onMomentChanged: {
        if (moment) {
            kept = moment;
            open(Kit.Spec.lead);
        } else if (note.torn) {
            gone();
        } else {
            close();
        }
    }
    onClosed: if (!moment) gone()
    Component.onCompleted: {
        risen = rise;
        placed = true;
        if (moment) {
            kept = moment;
            open(Kit.Spec.lead);
        }
    }

    // up at once, and down only after the one that left is out of the way. One that leaves
    // does it where it is
    property bool placed: false
    onRiseChanged: shift()
    onStandsChanged: shift()
    function shift(): void {
        if (!placed)
            return;
        shifts.stop();
        if (!stands || rise === risen)
            return;
        wait.duration = Motion.ms(rise > risen ? 0 : Spec.cornerClose);
        way.to = rise; // a binding would still have the last one here
        shifts.start();
    }
    SequentialAnimation {
        id: shifts
        PauseAnimation { id: wait }
        Morph { id: way; target: root; property: "risen" }
    }

    Life {
        moment: root.moment
        paused: root.paused
    }
    HoverHandler { id: pointer }

    NoteRow {
        id: note
        card: true
        film: film
        anchors.fill: parent
        anchors.leftMargin: Spec.cardLeft
        anchors.rightMargin: Spec.cardRight
        note: visible ? root.kept.what : null
        alarm: root.critical
        visible: root.kind === "notification"
        // its app may take it back, and then there is nothing left to show
        opacity: note ? 1 : 0
        onDismissed: Island.Moments.end(root.kept.key)
        onUsed: Island.Moments.end(root.kept.key)
    }
    Said {
        id: said
        anchors.fill: parent
        anchors.leftMargin: Spec.cardLeft
        anchors.rightMargin: Spec.cardRight
        moment: visible ? root.kept : null
        visible: !["", "level", "notification"].includes(root.kind)
        onUsed: Island.Moments.end(root.kept.key)
    }
    TearOff {
        id: film
        anchors.fill: parent
        radius: root.radius
    }
}
