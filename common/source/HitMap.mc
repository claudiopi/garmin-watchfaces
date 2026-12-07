import Toybox.Lang;

// Tappable zones of the screen and what each one does: a complication type to open, or a negative
// action of the face's own (complication types are never negative).
class HitMap {
    private var _zones as Array<Array<Number>> = [];   // [x, y, width, height, action]

    function clear() as Void {
        _zones = [];
    }

    function add(x as Number, y as Number, width as Number, height as Number, action as Number) as Void {
        _zones.add([x, y, width, height, action]);
    }

    function find(x as Number, y as Number) as Number? {
        for (var i = 0; i < _zones.size(); i++) {
            var zone = _zones[i];
            if (x >= zone[0] && x < zone[0] + zone[2] && y >= zone[1] && y < zone[1] + zone[3]) {
                return zone[4];
            }
        }
        return null;
    }
}
