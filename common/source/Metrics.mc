import Toybox.Activity;
import Toybox.ActivityMonitor;
import Toybox.Complications;
import Toybox.Lang;
import Toybox.SensorHistory;
import Toybox.System;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.UserProfile;

// Reads the watch data. Each function returns null if the data is not available.
module Metrics {
    // History to scan to find the latest valid sample (the most recent one may be empty).
    const HISTORY_SAMPLES = 12;

    function battery() as Number {
        return System.getSystemStats().battery.toNumber();
    }

    function heartRate() as Number? {
        var info = Activity.getActivityInfo();
        if (info != null && info.currentHeartRate != null) {
            return info.currentHeartRate;
        }
        var sample = ActivityMonitor.getHeartRateHistory(1, true).next();
        if (sample != null && sample.heartRate != null && sample.heartRate != ActivityMonitor.INVALID_HR_SAMPLE) {
            return sample.heartRate;
        }
        return null;
    }

    function steps() as Number? {
        return ActivityMonitor.getInfo().steps;
    }

    // Active calories for the day: the total minus the resting calories burned since midnight.
    // Connect IQ does not expose active calories; resting ones are estimated with the formula Garmin
    // uses (basal metabolic rate from sex, age, height and weight, prorated by the time of day).
    function activeCalories() as Number? {
        var total = ActivityMonitor.getInfo().calories;
        var profile = UserProfile.getProfile();
        var weight = profile.weight;        // grams
        var height = profile.height;        // centimeters
        var birthYear = profile.birthYear;
        if (total == null || weight == null || height == null || birthYear == null) {
            return null;   // without a full profile the resting part can't be estimated
        }
        var now = Gregorian.info(Time.now(), Time.FORMAT_SHORT);
        var resting = restingCalories(profile.gender == UserProfile.GENDER_FEMALE, now.year - birthYear,
                                      height, weight, (now.hour as Number) * 60 + (now.min as Number));
        var active = total - resting;
        return active > 0 ? active : 0;
    }

    // Resting calories burned from midnight until minuteOfDay, for a body of the given sex, age (years),
    // height (cm) and weight (g).
    function restingCalories(female as Boolean, age as Number, height as Number, weight as Number,
                             minuteOfDay as Number) as Number {
        var perDay = (female ? -197.6 : 5.2) - 6.116 * age + 7.628 * height + 12.2 * weight / 1000.0;
        return (perDay * minuteOfDay / 1440).toNumber();
    }

    // First the value the watch publishes (the same one native watch faces show); otherwise, the history.
    function bodyBattery() as Number? {
        try {
            var complication = Complications.getComplication(
                new Complications.Id(Complications.COMPLICATION_TYPE_BODY_BATTERY));
            var value = complication != null ? complication.value : null;
            if (value instanceof Number || value instanceof Float || value instanceof Long || value instanceof Double) {
                return (value as Numeric).toNumber();
            }
        } catch (e) {
            // no complication: fall back to the history
        }
        if ((Toybox has :SensorHistory) && (SensorHistory has :getBodyBatteryHistory)) {
            var latest = latestValue(SensorHistory.getBodyBatteryHistory({:period => HISTORY_SAMPLES}));
            return latest != null ? latest.toNumber() : null;
        }
        return null;
    }

    // Temperature from the watch sensor, in degrees Celsius.
    function watchTemperature() as Float? {
        if ((Toybox has :SensorHistory) && (SensorHistory has :getTemperatureHistory)) {
            var latest = latestValue(SensorHistory.getTemperatureHistory({:period => HISTORY_SAMPLES}));
            return latest != null ? latest.toFloat() : null;
        }
        return null;
    }

    // First non-empty sample in the history (ordered from newest to oldest).
    function latestValue(history as SensorHistory.SensorHistoryIterator) as Numeric? {
        var sample = history.next();
        while (sample != null) {
            if (sample.data != null) {
                return sample.data as Numeric;
            }
            sample = history.next();
        }
        return null;
    }
}

// Snapshot of all the data at one moment, to draw a consistent screen.
class Readings {
    var battery as Number;
    var bodyBattery as Number?;
    var heartRate as Number?;
    var steps as Number?;
    var calories as Number?;      // active
    var temperature as Float?;

    function initialize() {
        battery = Metrics.battery();
        bodyBattery = Metrics.bodyBattery();
        heartRate = Metrics.heartRate();
        steps = Metrics.steps();
        calories = Metrics.activeCalories();
        temperature = Metrics.watchTemperature();
    }
}
