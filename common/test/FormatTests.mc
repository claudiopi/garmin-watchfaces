import Toybox.Lang;
import Toybox.Test;

(:test)
function formatClockPadsHourIn24HourMode(logger as Logger) as Boolean {
    Test.assertEqual(Format.clock(9, 5, true), "09:05");
    return true;
}

(:test)
function formatClockShowsMidnightAndNoonAsTwelveIn12HourMode(logger as Logger) as Boolean {
    Test.assertEqual(Format.clock(0, 5, false), "12:05");
    Test.assertEqual(Format.clock(12, 0, false), "12:00");
    return true;
}

(:test)
function formatClockDropsHourPaddingIn12HourMode(logger as Logger) as Boolean {
    Test.assertEqual(Format.clock(13, 7, false), "1:07");
    return true;
}

(:test)
function formatShowsDashesWhenDataIsMissing(logger as Logger) as Boolean {
    Test.assertEqual(Format.number(null), Format.NO_DATA);
    Test.assertEqual(Format.thousands(null, ","), Format.NO_DATA);
    Test.assertEqual(Format.degrees(null, false), Format.NO_DATA);
    return true;
}

(:test)
function formatPercentAppendsSign(logger as Logger) as Boolean {
    Test.assertEqual(Format.percent(50), "50%");
    return true;
}

(:test)
function formatThousandsGroupsWithTheGivenSeparator(logger as Logger) as Boolean {
    Test.assertEqual(Format.thousands(999, ","), "999");
    Test.assertEqual(Format.thousands(1000, ","), "1,000");
    Test.assertEqual(Format.thousands(12045, "."), "12.045");
    return true;
}

(:test)
function formatDegreesRoundsCelsius(logger as Logger) as Boolean {
    Test.assertEqual(Format.degrees(31.4, false), "31°");
    Test.assertEqual(Format.degrees(31.6, false), "32°");
    return true;
}

(:test)
function formatDegreesConvertsToFahrenheit(logger as Logger) as Boolean {
    Test.assertEqual(Format.degrees(0.0, true), "32°");
    Test.assertEqual(Format.degrees(100.0, true), "212°");
    return true;
}
