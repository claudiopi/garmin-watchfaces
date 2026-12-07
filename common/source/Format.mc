import Toybox.Lang;
import Toybox.Math;
import Toybox.System;

// Conversion of values to display text.
module Format {
    const NO_DATA = "--";

    // Time in the watch's format: "09:05" in 24-hour mode, "9:05" in 12-hour mode.
    function time(clock as System.ClockTime) as String {
        return clock(clock.hour, clock.min, System.getDeviceSettings().is24Hour);
    }

    function clock(hour as Number, minute as Number, is24Hour as Boolean) as String {
        var minutes = minute.format("%02d");
        if (is24Hour) {
            return hour.format("%02d") + ":" + minutes;
        }
        var hour12 = hour % 12;
        return (hour12 == 0 ? 12 : hour12).format("%d") + ":" + minutes;
    }

    function number(value as Number?) as String {
        return value == null ? NO_DATA : value.format("%d");
    }

    function percent(value as Number) as String {
        return value.format("%d") + "%";
    }

    // Groups thousands with the language's separator: 1854 -> "1,854" or "1.854".
    function thousands(value as Number?, separator as String) as String {
        if (value == null) {
            return NO_DATA;
        }
        if (value < 1000) {
            return value.format("%d");
        }
        return (value / 1000).format("%d") + separator + (value % 1000).format("%03d");
    }

    // Temperature in the units chosen on the watch; takes degrees Celsius.
    function temperature(celsius as Float?) as String {
        return degrees(celsius, System.getDeviceSettings().temperatureUnits == System.UNIT_STATUTE);
    }

    function degrees(celsius as Float?, fahrenheit as Boolean) as String {
        if (celsius == null) {
            return NO_DATA;
        }
        var value = fahrenheit ? celsius * 9 / 5 + 32 : celsius;
        return Math.round(value).toNumber().format("%d") + "°";
    }
}
