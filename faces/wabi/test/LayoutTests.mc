import Toybox.Lang;
import Toybox.Math;
import Toybox.Test;


(:test)
function chipLayoutKeepsChipsInsideTheScreen(logger as Logger) as Boolean {
    for (var i = 0; i < LayoutAssert.SIZES.size(); i++) {
        var size = LayoutAssert.SIZES[i];
        var layout = new ChipLayout(size);
        LayoutAssert.pillsInsideCircle(layout.chipCenters, layout.chipWidth, layout.chipHeight, size, size / 2);
    }
    return true;
}

(:test)
function chipLayoutChipsDoNotOverlap(logger as Logger) as Boolean {
    for (var i = 0; i < LayoutAssert.SIZES.size(); i++) {
        var layout = new ChipLayout(LayoutAssert.SIZES[i]);
        LayoutAssert.noOverlap(layout.chipCenters, layout.chipWidth, layout.chipHeight);
    }
    return true;
}

(:test)
function arcLayoutKeepsChipsInsideTheGauges(logger as Logger) as Boolean {
    for (var i = 0; i < LayoutAssert.SIZES.size(); i++) {
        var size = LayoutAssert.SIZES[i];
        var layout = new ArcLayout(size);
        LayoutAssert.pillsInsideCircle(layout.chipCenters, layout.chipWidth, layout.chipHeight, size,
                                layout.clearRadius);
    }
    return true;
}

(:test)
function arcLayoutChipsDoNotOverlap(logger as Logger) as Boolean {
    for (var i = 0; i < LayoutAssert.SIZES.size(); i++) {
        var layout = new ArcLayout(LayoutAssert.SIZES[i]);
        LayoutAssert.noOverlap(layout.chipCenters, layout.chipWidth, layout.chipHeight);
    }
    return true;
}

// Helpers for the layout tests; (:test) keeps them out of the watch face build.
(:test)
module LayoutAssert {
    // Screen sizes of the devices in the manifest: fenix 8 47 mm and fenix 8 Pro 47 mm, both AMOLED.
    const SIZES = [454];

    // A pill is a w x h rectangle with round ends: it fits when both end circles fit.
    function pillsInsideCircle(centers as Array<Array<Number>>, w as Number, h as Number, size as Number,
                               radius as Number) as Void {
        var c = size / 2;
        for (var i = 0; i < centers.size(); i++) {
            var x = centers[i][0];
            var y = centers[i][1];
            var ends = [x - w / 2 + h / 2, x + w / 2 - h / 2];
            for (var e = 0; e < ends.size(); e++) {
                var dx = (ends[e] - c).toFloat();
                var dy = (y - c).toFloat();
                Test.assertMessage(Math.sqrt(dx * dx + dy * dy) + h / 2 <= radius,
                                   "chip " + i + " leaves a " + size + " px screen");
            }
        }
    }

    function noOverlap(centers as Array<Array<Number>>, w as Number, h as Number) as Void {
        for (var i = 0; i < centers.size(); i++) {
            for (var j = i + 1; j < centers.size(); j++) {
                var apartX = (centers[i][0] - centers[j][0]).abs() >= w;
                var apartY = (centers[i][1] - centers[j][1]).abs() >= h;
                Test.assertMessage(apartX || apartY, "chips " + i + " and " + j + " overlap");
            }
        }
    }
}
