import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

// Settings menu on the watch (Watch Face > Customize). Connect IQ offers it, like the phone's settings,
// only for faces installed from the Store; a sideloaded face changes its theme by touching and holding the time.
module SettingsMenu {
    // Each setting: [property, title, options in the order of their values (0, 1, ...)].
    function entries() as Array<Array> {
        return [
            ["Theme", Rez.Strings.ThemeTitle,
                [Rez.Strings.ThemeIce, Rez.Strings.ThemeFire, Rez.Strings.ThemeMint,
                 Rez.Strings.ThemeViolet, Rez.Strings.ThemeWhite]],
            ["BackgroundPattern", Rez.Strings.BgTitle,
                [Rez.Strings.BgBlack, Rez.Strings.BgTopo, Rez.Strings.BgCircuit]],
            ["BatteryStyle", Rez.Strings.BatteryStyleTitle,
                [Rez.Strings.BatteryStyleChips, Rez.Strings.BatteryStyleArcs]]
        ];
    }

    function create() as [WatchUi.Views, WatchUi.InputDelegates] {
        var menu = new WatchUi.Menu2({:title => Rez.Strings.SettingsTitle});
        var list = entries();
        for (var i = 0; i < list.size(); i++) {
            var entry = list[i];
            var options = entry[2] as Array<ResourceId>;
            menu.addItem(new WatchUi.MenuItem(entry[1] as ResourceId, options[current(entry)], i, null));
        }
        return [menu, new SettingsMenuDelegate()];
    }

    function current(entry as Array) as Number {
        return SettingValue.index(entry[0] as String, (entry[2] as Array).size());
    }
}

// Main menu: picking a setting opens the list of its options with the current one selected.
class SettingsMenuDelegate extends WatchUi.Menu2InputDelegate {
    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var entry = SettingsMenu.entries()[item.getId() as Number];
        var options = entry[2] as Array<ResourceId>;
        var menu = new WatchUi.Menu2({:title => entry[1] as ResourceId});
        for (var i = 0; i < options.size(); i++) {
            menu.addItem(new WatchUi.MenuItem(options[i], null, i, null));
        }
        menu.setFocus(SettingsMenu.current(entry));
        WatchUi.pushView(menu, new SettingsOptionDelegate(entry, item), WatchUi.SLIDE_LEFT);
    }
}

// Option list of a setting: saves the chosen one, applies it to the watch face and goes back to the menu.
class SettingsOptionDelegate extends WatchUi.Menu2InputDelegate {
    private var _entry as Array;
    private var _parentItem as WatchUi.MenuItem;

    function initialize(entry as Array, parentItem as WatchUi.MenuItem) {
        Menu2InputDelegate.initialize();
        _entry = entry;
        _parentItem = parentItem;
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var value = item.getId() as Number;
        Application.Properties.setValue(_entry[0] as String, value);
        _parentItem.setSubLabel((_entry[2] as Array<ResourceId>)[value]);
        (Application.getApp() as WabiApp).onSettingsChanged();
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}
