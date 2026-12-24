import QtQuick
import qs

// The mark under what is selected. The edge on the side it goes to arrives first and the
// opposite one follows, so it stretches on the way. Give it places in the coordinates of
// the list, so that it moves with it.
RowMark {
    id: root

    onTile: false

    property real leftAt: 0
    property real topAt: 0
    property real rightAt: 0
    property real bottomAt: 0

    x: leftAt
    y: topAt
    width: Math.max(0, rightAt - leftAt)
    height: Math.max(0, bottomAt - topAt)
    color: Livery.bgHover

    // there at once
    function put(place: rect, corner: real): void {
        for (const edge of [lefts, tops, rights, bottoms, corners])
            edge.stop();
        leftAt = place.x;
        topAt = place.y;
        rightAt = place.x + place.width;
        bottomAt = place.y + place.height;
        radius = corner;
    }

    // from where the edges are now
    function go(place: rect, corner: real): void {
        const end = { x: place.x + place.width, y: place.y + place.height };
        lefts.go(place.x, place.x < leftAt);
        rights.go(end.x, end.x > rightAt);
        tops.go(place.y, place.y < topAt);
        bottoms.go(end.y, end.y > bottomAt);
        corners.go(corner, false);
    }

    component Edge: Morph {
        target: root

        function go(place: real, first: bool): void {
            // called again with the same place, it goes on as it was
            if (running ? to === place : target[property] === place)
                return;
            stop();
            duration = Motion.ms(first ? Spec.lead : Livery.durationContentFade);
            to = place;
            start();
        }
    }
    Edge { id: lefts; property: "leftAt" }
    Edge { id: tops; property: "topAt" }
    Edge { id: rights; property: "rightAt" }
    Edge { id: bottoms; property: "bottomAt" }
    Edge { id: corners; property: "radius" }
}
