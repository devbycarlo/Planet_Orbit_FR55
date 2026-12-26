using Toybox.Activity;
using Toybox.System;
using Toybox.Time;
using Toybox.Time.Gregorian;
using Toybox.WatchUi;

// Shared base watch face class adapted from designbycarlo/mc-garmin-fr55-clock.
// Manages sleep state, render cache invalidation, once-per-minute battery polling,
// and compact day-of-week/heart-rate formatting.
class BaseFaceView extends WatchUi.WatchFace {

    var isSleeping = false;

    // Last rendered key values to skip redundant redraws while sleeping
    var lastMinuteKey = -1;
    var lastBatteryPct = -1;
    var batteryMinute = -1;

    function initialize() {
        WatchFace.initialize();
    }

    function onShow() {
        invalidateCache();
    }

    function onEnterSleep() {
        isSleeping = true;
        invalidateCache();
        WatchUi.requestUpdate();
    }

    function onExitSleep() {
        isSleeping = false;
        invalidateCache();
        WatchUi.requestUpdate();
    }

    function onHide() {
    }

    function invalidateCache() {
        lastMinuteKey = -1;
        lastBatteryPct = -1;
        batteryMinute = -1;
    }

    // 2-letter compact day code matching designbycarlo/mc-garmin-fr55-clock style
    function getDayCode(dow) {
        if (dow == 1) { return "SU"; }
        else if (dow == 2) { return "MO"; }
        else if (dow == 3) { return "TU"; }
        else if (dow == 4) { return "WE"; }
        else if (dow == 5) { return "TH"; }
        else if (dow == 6) { return "FR"; }
        else { return "SA"; }
    }

    // Poll battery at most once per minute (matching reference repo optimization)
    function readBatteryPct(currentMinute) {
        if (lastBatteryPct < 0 || currentMinute != batteryMinute) {
            var pct = System.getSystemStats().battery.toNumber();
            if (pct < 0) { pct = 0; }
            if (pct > 100) { pct = 100; }
            lastBatteryPct = pct;
            batteryMinute = currentMinute;
        }
        return lastBatteryPct;
    }

    // Safe live heart rate readout (no extra manifest permissions required)
    function readHeartRateString() {
        var info = Activity.getActivityInfo();
        if (info != null && info.currentHeartRate != null) {
            return info.currentHeartRate.format("%d");
        }
        return "--";
    }
}
