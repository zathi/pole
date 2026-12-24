import qs
import qs.kit
import qs.kit as Kit

// The ground of a card of the settings: the light of a tile and its line. It rests on the
// window, so it has no shadow.
TileSurface {
    elevation: Kit.Spec.floating(look).filter(layer => layer.blur === 0)
}
