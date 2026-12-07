import Toybox.Lang;

// Fixed watch face colors and color utilities.
module Palette {
    const TEXT = 0xFFFFFF;
    const GREEN = 0x30D158;
    const YELLOW = 0xFFD60A;
    const ORANGE = 0xFF9F0A;
    const RED = 0xFF3B30;

    // Watch battery: green from 50 %, yellow from 30 %, orange from 15 %, red below that.
    function batteryColor(level as Number) as Number {
        return level >= 50 ? GREEN : level >= 30 ? YELLOW : level >= 15 ? ORANGE : RED;
    }

    // Body Battery with Garmin's ranges: high 76-100, medium 51-75, low 26-50, very low 0-25.
    function bodyBatteryColor(level as Number) as Number {
        return level >= 76 ? GREEN : level >= 51 ? YELLOW : level >= 26 ? ORANGE : RED;
    }

    // Linear blend between two 0xRRGGBB colors; t = 0 returns from, t = 1 returns to.
    function mix(from as Number, to as Number, t as Float) as Number {
        var r = channel(from, 16) + ((channel(to, 16) - channel(from, 16)) * t);
        var g = channel(from, 8) + ((channel(to, 8) - channel(from, 8)) * t);
        var b = channel(from, 0) + ((channel(to, 0) - channel(from, 0)) * t);
        return (r.toNumber() << 16) | (g.toNumber() << 8) | b.toNumber();
    }

    function channel(color as Number, shift as Number) as Number {
        return (color >> shift) & 0xFF;
    }
}
