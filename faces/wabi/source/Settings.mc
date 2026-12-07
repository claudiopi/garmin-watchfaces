import Toybox.Application;
import Toybox.Lang;

// Settings the user picks from Connect IQ on the phone (see resources/settings) or from the
// watch menu (SettingsMenu).
class Settings {
    // Themes: [top time color, bottom time color, chip background].
    // The index matches the "Theme" property and the list in settings.xml.
    private const THEMES = [
        [0xFFFFFF, 0x96BEFF, 0x1C1C20],   // 0 Ice
        [0xFFD60A, 0xFF453A, 0x261A12],   // 1 Fire
        [0xD2FFEB, 0x00C78C, 0x13201B],   // 2 Mint
        [0xFFB4FF, 0x7A5CFF, 0x1E1828],   // 3 Violet
        [0xFFFFFF, 0xFFFFFF, 0x1C1C1E]    // 4 White
    ];

    var timeTopColor as Number = 0;
    var timeBottomColor as Number = 0;
    var chipColor as Number = 0;
    var accentColor as Number = 0;   // theme color for details (midpoint of the time gradient)
    // Background: index of the "BackgroundPattern" property (0 black, 1 topographic, 2 circuit).
    var background as Number = 0;
    var batteryArcs as Boolean = false;   // batteries as semicircles instead of chips

    function initialize() {
        load();
    }

    function load() as Void {
        var theme = THEMES[SettingValue.index("Theme", THEMES.size())] as Array<Number>;
        timeTopColor = theme[0];
        timeBottomColor = theme[1];
        chipColor = theme[2];
        accentColor = Palette.mix(timeTopColor, timeBottomColor, 0.5);
        background = SettingValue.index("BackgroundPattern", 3);
        batteryArcs = SettingValue.index("BatteryStyle", 2) == 1;
    }

    // Saves the next color theme (wrapping around); call load() or onSettingsChanged() to apply it.
    function nextTheme() as Void {
        var next = (SettingValue.index("Theme", THEMES.size()) + 1) % THEMES.size();
        Application.Properties.setValue("Theme", next);
    }
}

// One place for reading a setting, shared by the face and the watch menu.
module SettingValue {
    // Fallbacks when a property is missing or invalid; they match resources/settings/properties.xml.
    const DEFAULTS = {"Theme" => 1, "BackgroundPattern" => 2, "BatteryStyle" => 1};

    // The setting's value in [0, count), or its default.
    function index(key as String, count as Number) as Number {
        var value = Application.Properties.getValue(key);
        if (value instanceof Number && value >= 0 && value < count) {
            return value;
        }
        return DEFAULTS[key] as Number;
    }
}
