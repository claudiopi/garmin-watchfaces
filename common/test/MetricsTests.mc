import Toybox.Lang;
import Toybox.Test;

// 40-year-old, 180 cm, 80 kg: (5.2 - 6.116 * 40 + 7.628 * 180 + 12.2 * 80) = 2109.6 kcal a day.
(:test)
function metricsRestingCaloriesCoverWholeDayAtMidnight(logger as Logger) as Boolean {
    Test.assertEqual(Metrics.restingCalories(false, 40, 180, 80000, 1440), 2109);
    return true;
}

(:test)
function metricsRestingCaloriesAreProratedByTimeOfDay(logger as Logger) as Boolean {
    Test.assertEqual(Metrics.restingCalories(false, 40, 180, 80000, 0), 0);
    Test.assertEqual(Metrics.restingCalories(false, 40, 180, 80000, 720), 1054);
    return true;
}

(:test)
function metricsRestingCaloriesAreLowerForWomen(logger as Logger) as Boolean {
    Test.assertEqual(Metrics.restingCalories(true, 40, 180, 80000, 1440), 1906);
    return true;
}
