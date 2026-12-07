import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

// Entry point. Creates the shared settings, the view and the touch handler.
class WabiApp extends Application.AppBase {
    private var _settings as Settings?;
    private var _view as WabiView?;

    function initialize() {
        AppBase.initialize();
    }

    function getInitialView() as [WatchUi.Views] or [WatchUi.Views, WatchUi.InputDelegates] {
        var settings = new Settings();
        var view = new WabiView(settings);
        _settings = settings;
        _view = view;
        return [view, new WabiDelegate(view)];
    }

    // Settings menu on the watch (Customize watch face).
    function getSettingsView() as [WatchUi.Views] or [WatchUi.Views, WatchUi.InputDelegates] or Null {
        return SettingsMenu.create();
    }

    function nextTheme() as Void {
        if (_settings != null) {
            _settings.nextTheme();
        }
        onSettingsChanged();
    }

    // The user changed a setting, from the phone or from the watch menu.
    function onSettingsChanged() as Void {
        if (_settings != null) {
            _settings.load();
        }
        if (_view != null) {
            _view.invalidate();
        }
        WatchUi.requestUpdate();
    }
}
