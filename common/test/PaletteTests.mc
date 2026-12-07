import Toybox.Lang;
import Toybox.Test;

(:test)
function paletteBatteryColorFollowsThresholds(logger as Logger) as Boolean {
    Test.assertEqual(Palette.batteryColor(50), Palette.GREEN);
    Test.assertEqual(Palette.batteryColor(49), Palette.YELLOW);
    Test.assertEqual(Palette.batteryColor(30), Palette.YELLOW);
    Test.assertEqual(Palette.batteryColor(29), Palette.ORANGE);
    Test.assertEqual(Palette.batteryColor(15), Palette.ORANGE);
    Test.assertEqual(Palette.batteryColor(14), Palette.RED);
    return true;
}

(:test)
function paletteBodyBatteryColorFollowsGarminRanges(logger as Logger) as Boolean {
    Test.assertEqual(Palette.bodyBatteryColor(76), Palette.GREEN);
    Test.assertEqual(Palette.bodyBatteryColor(75), Palette.YELLOW);
    Test.assertEqual(Palette.bodyBatteryColor(51), Palette.YELLOW);
    Test.assertEqual(Palette.bodyBatteryColor(50), Palette.ORANGE);
    Test.assertEqual(Palette.bodyBatteryColor(26), Palette.ORANGE);
    Test.assertEqual(Palette.bodyBatteryColor(25), Palette.RED);
    return true;
}

(:test)
function paletteMixReturnsEndsAndBlendsChannels(logger as Logger) as Boolean {
    Test.assertEqual(Palette.mix(0x102030, 0xF0E0D0, 0.0), 0x102030);
    Test.assertEqual(Palette.mix(0x102030, 0xF0E0D0, 1.0), 0xF0E0D0);
    Test.assertEqual(Palette.mix(0x000000, 0xFF0080, 0.5), 0x7F0040);
    return true;
}
