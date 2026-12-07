import Toybox.Lang;
import Toybox.Test;

(:test)
function hitMapFindsZoneFromItsCornerToJustBeforeItsSize(logger as Logger) as Boolean {
    var hits = new HitMap();
    hits.add(10, 20, 30, 40, 7);
    Test.assert(hits.find(10, 20) == 7);
    Test.assert(hits.find(39, 59) == 7);
    Test.assert(hits.find(40, 59) == null);
    Test.assert(hits.find(39, 60) == null);
    return true;
}

(:test)
function hitMapForgetsZonesWhenCleared(logger as Logger) as Boolean {
    var hits = new HitMap();
    hits.add(0, 0, 10, 10, -1);
    hits.clear();
    Test.assert(hits.find(5, 5) == null);
    return true;
}
