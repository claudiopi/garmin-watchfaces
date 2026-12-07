import Toybox.Lang;
import Toybox.WatchUi;

// A chip on the watch face: icon + text on a pill, optionally with a progress bar.
class Chip {
    var icon as WatchUi.BitmapResource?;   // null: a battery icon is drawn instead (battery chip)
    var text as String;
    var complicationType as Number?;       // widget opened when tapped; null if it opens nothing
    var progress as Number?;               // 0-100 for chips with a bar; null if it has none
    var progressColor as Number;

    function initialize(icon as WatchUi.BitmapResource?, text as String, complicationType as Number?,
                        progress as Number?, progressColor as Number) {
        self.icon = icon;
        self.text = text;
        self.complicationType = complicationType;
        self.progress = progress;
        self.progressColor = progressColor;
    }
}
