import Toybox.Application;
import Toybox.Complications;
import Toybox.Lang;
import Toybox.WatchUi;

// Wabi's own tap actions, stored in the HitMap next to complication types (which are never negative).
module WabiAction {
    const NEXT_THEME = -1;
}

// Touching and holding a chip opens the native widget for that data, like Garmin's own watch faces; on the time it
// switches to the next color theme, the one way to change it on a sideloaded face (see SettingsMenu).
// onTap is left alone: Connect IQ calls it only in the watch face's configuration mode.
class WabiDelegate extends WatchUi.WatchFaceDelegate {
    private var _view as WabiView;

    function initialize(view as WabiView) {
        WatchFaceDelegate.initialize();
        _view = view;
    }

    function onPress(clickEvent as WatchUi.ClickEvent) as Boolean {
        return handle(clickEvent);
    }

    private function handle(clickEvent as WatchUi.ClickEvent) as Boolean {
        var xy = clickEvent.getCoordinates();
        var action = _view.actionAt(xy[0], xy[1]);
        if (action == null) {
            return false;
        }
        if (action == WabiAction.NEXT_THEME) {
            (Application.getApp() as WabiApp).nextTheme();
            return true;
        }
        try {
            Complications.exitTo(new Complications.Id(action as Complications.Type));
            return true;
        } catch (e) {
            return false;
        }
    }
}
