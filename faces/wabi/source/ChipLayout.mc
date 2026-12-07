import Toybox.Lang;
import Toybox.Math;

// Watch face geometry, computed once per screen size:
// six equal chips in three rows (top, middle, bottom) and the time between the top and middle rows.
class ChipLayout {
    // Proportions relative to the screen diameter.
    private const CHIP_WIDTH = 0.335;
    private const CHIP_HEIGHT = 0.11;
    private const GAP = 0.03;
    private const MAX_REACH = 0.42;   // chips never go farther from the center than this
    private const EDGE_MARGIN = 3;    // free pixels between a chip and the screen edge

    var chipWidth as Number;
    var chipHeight as Number;
    var chipCenters as Array<Array<Number>>;   // [x, y]: top left/right, middle left/right, bottom left/right
    var timeCenterY as Number;

    function initialize(size as Number) {
        var c = size / 2;
        var gap = (size * GAP).toNumber();
        chipWidth = (size * CHIP_WIDTH).toNumber();
        chipHeight = (size * CHIP_HEIGHT).toNumber();
        var w = chipWidth;
        var h = chipHeight;

        // Top and bottom rows: the two chips sit almost together so they can go as far as possible
        // from the time; they are placed at the largest vertical distance where they still fit in the circle.
        var innerX = w / 2 + gap / 4;
        var reach = (c - 1 - h / 2).toFloat();
        var halfRow = (w + gap / 4 - h / 2).toFloat();
        var rowDistance = Math.sqrt(reach * reach - halfRow * halfRow).toNumber();
        var topY = c - rowDistance;
        var bottomY = c + rowDistance;
        var middleY = bottomY - h - gap;

        // Middle row: the screen is wider there, so the chips go against the edges.
        var middleX = edgeReach(size, middleY, h) - w / 2;
        if (middleX < innerX) {
            middleX = innerX;
        }

        chipCenters = [
            [c - innerX, topY], [c + innerX, topY],
            [c - middleX, middleY], [c + middleX, middleY],
            [c - innerX, bottomY], [c + innerX, bottomY]
        ];
        timeCenterY = (topY + middleY) / 2;
    }

    // Horizontal distance from the center to where a pill of height h centered at y reaches:
    // its rounded end touches the edge of the round screen.
    private function edgeReach(size as Number, y as Number, h as Number) as Number {
        var limit = (size * MAX_REACH).toNumber();
        var radius = size / 2 - EDGE_MARGIN - h / 2;
        var dy = (y - size / 2).abs();
        if (dy >= radius) {
            return limit;
        }
        var reach = Math.sqrt(radius * radius - dy * dy).toNumber() + h / 2;
        return reach < limit ? reach : limit;
    }
}
