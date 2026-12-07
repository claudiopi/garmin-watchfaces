import Toybox.Lang;
import Toybox.Math;

// Geometry for the "Arcs" style: the watch battery is a semicircle along the top edge and Body
// Battery one along the bottom edge, each with its value; in between, the time and four chips.
class ArcLayout {
    // Proportions relative to the screen diameter.
    private const GAUGE_WIDTH = 0.0135;     // thickness of the semicircles
    private const LABEL_DISTANCE = 0.395;   // distance from the center to the arc labels
    private const LABEL_HALF_HEIGHT = 0.035;
    private const CHIP_WIDTH = 0.32;
    private const CHIP_HEIGHT = 0.11;
    private const GAP = 0.025;

    var arcSpan as Number = 150;            // degrees of each arc, centered at the top and bottom

    var gaugeWidth as Number;
    var margin as Number = 3;               // pixels between the arcs and the screen edge
    // Radius inside which nothing touches the arcs, their inward glow (up to about 1.6 arc widths) included.
    var clearRadius as Number;
    var topLabelY as Number;
    var bottomLabelY as Number;
    var chipWidth as Number;
    var chipHeight as Number;
    var chipCenters as Array<Array<Number>>;   // [x, y]: middle left/right, bottom left/right
    var timeCenterY as Number;

    function initialize(size as Number) {
        var c = size / 2;
        gaugeWidth = (size * GAUGE_WIDTH).toNumber();
        clearRadius = c - margin - 2 * gaugeWidth;
        topLabelY = c - (size * LABEL_DISTANCE).toNumber();
        bottomLabelY = c + (size * LABEL_DISTANCE).toNumber();
        chipWidth = (size * CHIP_WIDTH).toNumber();
        chipHeight = (size * CHIP_HEIGHT).toNumber();

        var gap = (size * GAP).toNumber();
        var labelHalf = (size * LABEL_HALF_HEIGHT).toNumber();
        var bottomY = bottomLabelY - labelHalf - gap - chipHeight / 2;
        var middleY = bottomY - chipHeight - gap;
        chipCenters = [
            [c - rowOffset(size, middleY, gap), middleY], [c + rowOffset(size, middleY, gap), middleY],
            [c - rowOffset(size, bottomY, gap), bottomY], [c + rowOffset(size, bottomY, gap), bottomY]
        ];
        timeCenterY = (topLabelY + labelHalf + middleY - chipHeight / 2) / 2;
    }

    // Horizontal distance from the screen center to the center of each chip in the row: as far out
    // as possible without touching the arc, but never closer in than leaving `gap` between the two chips.
    private function rowOffset(size as Number, y as Number, gap as Number) as Number {
        var radius = clearRadius - chipHeight / 2;
        var dy = (y - size / 2).abs();
        var minimum = chipWidth / 2 + gap / 2;
        if (dy >= radius) {
            return minimum;
        }
        var reach = Math.sqrt(radius * radius - dy * dy).toNumber() + chipHeight / 2 - chipWidth / 2;
        return reach > minimum ? reach : minimum;
    }
}
