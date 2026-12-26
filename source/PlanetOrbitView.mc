using Toybox.Application.Properties;
using Toybox.Graphics;
using Toybox.Lang;
using Toybox.Math;
using Toybox.System;
using Toybox.Time;
using Toybox.Time.Gregorian;

// Minimalist "Planet Orbit Concept Mode" watch face for Garmin Forerunner 55
// (208x208 round, 8-color MIP, API 3.4 / System 5, 96 KB watch face limit).
//
// Time-telling principle:
//   - Center dot = Sun / fixed axis anchor
//   - Inner larger planet = Hour (moves continuously at 30 deg/hr + 0.5 deg/min)
//   - Outer smaller planet = Minute (orbits adjacent to the 60-tick chapter ring)
class PlanetOrbitView extends BaseFaceView {

    // Proportions measured from the concept reference images scaled to 208x208
    const R_DIAL          = 84;
    const R_MINOR_OUT     = 93;
    const R_MAJOR_OUT     = 97;
    const R_CARD_OUT      = 100;
    const R_CONCEPT_MINOR = 88;
    const R_CONCEPT_MAJOR = 90;
    const R_CONCEPT_CARD = 87;
    const R_HOUR_NUM = 91;
    const R_FIVE_DOT      = 99;
    const R_FIVE_NUM      = 97;
    const R_HOUR_ORBIT    = 42;
    const R_MIN_ORBIT     = 73;
    const R_SEC_DOT       = 84;

    const SUN_RADIUS   = 8;
    const HOUR_RADIUS  = 8;
    const MIN_RADIUS   = 5;
    const SEC_RADIUS   = 2;

    // 8-color hardware native palette constants
    const C_BLACK  = 0x000000;
    const C_WHITE  = 0xFFFFFF;
    const C_RED    = 0xFF0000;
    const C_CYAN   = 0x00FFFF;

    var _cx = 104;
    var _cy = 104;
    var _geo = null;
    var _fiveLabels = ["60", "5", "10", "15", "20", "25", "30", "35", "40", "45", "50", "55"];

    // Active settings
    var _theme           = 1;
    var _chapterStyle    = 1;
    var _showOrbitTracks = false;
    var _secondsMode     = 0;
    var _dataOverlay     = 0;
    var _sleepBlackout   = false;

    // Resolved theme palette
    var _chapterBg   = C_BLACK;
    var _dialBg      = C_WHITE;
    var _tickColor   = C_WHITE;
    var _sunColor    = C_BLACK;
    var _hourColor   = C_BLACK;
    var _minColor    = C_BLACK;
    var _secColor    = C_RED;
    var _useRimRing  = false;

    function initialize() {
        BaseFaceView.initialize();
        reloadSettings();
    }

    function onLayout(dc) {
        _cx = dc.getWidth() / 2;
        _cy = dc.getHeight() / 2;
        _geo = new OrbitGeometry();
        _geo.setup(_cx, _cy);
        _geo.rDial = R_DIAL;
        _geo.rMinorOut = R_MINOR_OUT;
        _geo.rMajorOut = R_MAJOR_OUT;
        _geo.rCardOut = R_CARD_OUT;
        _geo.rConceptMinorOut = R_CONCEPT_MINOR;
        _geo.rConceptMajorOut = R_CONCEPT_MAJOR;
        _geo.rConceptCardOut = R_CONCEPT_CARD;
        _geo.rHourNum = R_HOUR_NUM;
        _geo.rFiveDot = R_FIVE_DOT;
        _geo.rFiveNum = R_FIVE_NUM;
        _geo.rHourOrbit = R_HOUR_ORBIT;
        _geo.rMinOrbit = R_MIN_ORBIT;
        _geo.computeAll();
    }

    function reloadSettings() {
        _theme           = readNumberProp("Theme", 0);
        _chapterStyle    = readNumberProp("ChapterStyle", 3);
        _showOrbitTracks = readBoolProp("ShowOrbitTracks", false);
        _secondsMode     = readNumberProp("SecondsMode", 0);
        _dataOverlay     = readNumberProp("DataOverlay", 0);
        _sleepBlackout   = readBoolProp("SleepBlackout", false);
        applyTheme(_theme);
        invalidateCache();
    }

    function applyTheme(themeId) {
        // Every color is an exact FR55 8-color native value for zero dithering
        if (themeId == 1) {
            // Dark (inverted monochrome)
            _chapterBg  = C_BLACK;
            _dialBg     = C_BLACK;
            _tickColor  = C_WHITE;
            _sunColor   = C_WHITE;
            _hourColor  = C_WHITE;
            _minColor   = C_WHITE;
            _secColor   = C_CYAN;
            _useRimRing = true;
        } else {
            // 0 = Light (faithful match to attached concept photos)
            _chapterBg  = C_BLACK;
            _dialBg     = C_WHITE;
            _tickColor  = C_WHITE;
            _sunColor   = C_BLACK;
            _hourColor  = C_BLACK;
            _minColor   = C_BLACK;
            _secColor   = C_RED;
            _useRimRing = false;
        }
    }

    function readNumberProp(key, fallback) {
        try {
            var val = Properties.getValue(key);
            if (val != null && (val instanceof Lang.Number)) {
                return val;
            }
        } catch (ex) {
        }
        return fallback;
    }

    function readBoolProp(key, fallback) {
        try {
            var val = Properties.getValue(key);
            if (val != null && (val instanceof Lang.Boolean)) {
                return val;
            }
        } catch (ex) {
        }
        return fallback;
    }

    function onUpdate(dc) {
        if (_geo == null) {
            onLayout(dc);
        }

        // Optional blackout mode matching designbycarlo/mc-garmin-fr55-clock
        if (isSleeping && _sleepBlackout) {
            dc.setColor(C_BLACK, C_BLACK);
            dc.clear();
            return;
        }

        var clockTime = System.getClockTime();
        var minuteKey = (clockTime.hour * 60) + clockTime.min;

        if (dc has :setAntiAlias) {
            dc.setAntiAlias(true);
        }

        // 1. Clear full bezel canvas to chapter background
        dc.setColor(_chapterBg, _chapterBg);
        dc.clear();

        // 2. Crisp 60-tick outer chapter ring
        drawChapterRing(dc);

        // 3. Inner dial disc
        dc.setColor(_dialBg, _dialBg);
        dc.fillCircle(_cx, _cy, R_DIAL);

        if (_useRimRing) {
            dc.setPenWidth(1);
            dc.setColor(_tickColor, Graphics.COLOR_TRANSPARENT);
            dc.drawCircle(_cx, _cy, R_DIAL);
        }

        // 4. Optional stippled drafting orbit rings
        if (_showOrbitTracks) {
            drawOrbitTracks(dc);
        }

        // 5. Optional subtle minimal data overlay (drawn BEFORE planets for clean eclipse layering)
        if (_dataOverlay > 0) {
            drawDataOverlay(dc, clockTime.min);
        }

        // 6. Compute smooth orbital angles
        var hourFrac = (clockTime.hour % 12) + (clockTime.min / 60.0);
        var minFrac = clockTime.min.toFloat();
        if (!isSleeping && _secondsMode > 0) {
            // Smooth sub-minute sweep only when awake
            minFrac += clockTime.sec / 60.0;
        }

        var hourAngle = (hourFrac / 12.0) * 2.0 * Math.PI - (Math.PI / 2.0);
        var minAngle = (minFrac / 60.0) * 2.0 * Math.PI - (Math.PI / 2.0);

        var hourPt = _geo.pointOnOrbit(R_HOUR_ORBIT, hourAngle);
        var minPt = _geo.pointOnOrbit(R_MIN_ORBIT, minAngle);

        var needHalo = _showOrbitTracks || (_dataOverlay > 0);

        // 7. Render the three celestial bodies
        // Center Sun / axis dot
        if (needHalo) {
            dc.setColor(_dialBg, _dialBg);
            dc.fillCircle(_cx, _cy, SUN_RADIUS + 2);
        }
        dc.setColor(_sunColor, _sunColor);
        dc.fillCircle(_cx, _cy, SUN_RADIUS);

        // Inner larger planet = HOUR
        if (needHalo) {
            dc.setColor(_dialBg, _dialBg);
            dc.fillCircle(hourPt[0], hourPt[1], HOUR_RADIUS + 2);
        }
        dc.setColor(_hourColor, _hourColor);
        dc.fillCircle(hourPt[0], hourPt[1], HOUR_RADIUS);

        // Outer smaller planet = MINUTE
        if (needHalo) {
            dc.setColor(_dialBg, _dialBg);
            dc.fillCircle(minPt[0], minPt[1], MIN_RADIUS + 2);
        }
        dc.setColor(_minColor, _minColor);
        dc.fillCircle(minPt[0], minPt[1], MIN_RADIUS);

        // 8. Optional awake satellite seconds dot riding the chapter border
        if (!isSleeping && _secondsMode == 1) {
            var secAngle = (clockTime.sec / 60.0) * 2.0 * Math.PI - (Math.PI / 2.0);
            var secPt = _geo.pointOnOrbit(R_SEC_DOT, secAngle);
            dc.setColor(_dialBg, _dialBg);
            dc.fillCircle(secPt[0], secPt[1], SEC_RADIUS + 1);
            dc.setColor(_secColor, _secColor);
            dc.fillCircle(secPt[0], secPt[1], SEC_RADIUS);
        }

        lastMinuteKey = minuteKey;
    }

    function drawChapterRing(dc) {
        dc.setColor(_tickColor, Graphics.COLOR_TRANSPARENT);

        var useConcept = (_chapterStyle == 3);
        var tickEndX = useConcept ? _geo.conceptTickX1 : _geo.tickX1;
        var tickEndY = useConcept ? _geo.conceptTickY1 : _geo.tickY1;

        // 48 minor 1-minute ticks (1px)
        dc.setPenWidth(1);
        for (var i = 0; i < 60; i++) {
            if ((i % 5) == 0) {
                continue;
            }
            dc.drawLine(_geo.tickX0[i], _geo.tickY0[i], tickEndX[i], tickEndY[i]);
        }

        // 12 major 5-minute ticks (2px)
        dc.setPenWidth(2);
        for (var j = 0; j < 60; j += 5) {
            if (_chapterStyle == 1 && (j % 15) == 0) {
                // Leave clean space for upright cardinal numerals 60/15/30/45
                continue;
            }
            var ex = tickEndX[j];
            var ey = tickEndY[j];
            if (useConcept && (j % 15) == 0) {
                // Shorten cardinal ticks so the inner hour numerals 12/3/6/9 fit
                ex = _geo.cardTickX1[j];
                ey = _geo.cardTickY1[j];
            }
            dc.drawLine(_geo.tickX0[j], _geo.tickY0[j], ex, ey);
        }
        dc.setPenWidth(1);

        if (useConcept) {
            // Style 3: Full concept-watch outer minute markings (60, 5, 10, ..., 55)
            // plus the inner hour ring numerals 12/3/6/9
            MiniFont.drawCentered(dc, "12", _geo.hourNumX[0], _geo.hourNumY[0] - 2, 1, 1, _tickColor);
            MiniFont.drawCentered(dc, "3", _geo.hourNumX[3], _geo.hourNumY[3] - 2, 1, 1, _tickColor);
            MiniFont.drawCentered(dc, "6", _geo.hourNumX[6], _geo.hourNumY[6] - 2, 1, 1, _tickColor);
            MiniFont.drawCentered(dc, "9", _geo.hourNumX[9], _geo.hourNumY[9] - 2, 1, 1, _tickColor);
            for (var n = 0; n < 12; n++) {
                MiniFont.drawCentered(dc, _fiveLabels[n], _geo.fiveNumX[n], _geo.fiveNumY[n] - 2, 1, 1, _tickColor);
            }
        } else if (_chapterStyle == 1) {
            // Style 1: Upright crisp micro numerals at 12, 3, 6, 9
            MiniFont.drawCentered(dc, "60", _geo.fiveNumX[0], _geo.fiveNumY[0] - 2, 1, 1, _tickColor);
            MiniFont.drawCentered(dc, "15", _geo.fiveNumX[3], _geo.fiveNumY[3] - 2, 1, 1, _tickColor);
            MiniFont.drawCentered(dc, "30", _geo.fiveNumX[6], _geo.fiveNumY[6] - 2, 1, 1, _tickColor);
            MiniFont.drawCentered(dc, "45", _geo.fiveNumX[9], _geo.fiveNumY[9] - 2, 1, 1, _tickColor);
        } else if (_chapterStyle == 2) {
            // Style 2: Accent dots at every 5-minute mark on the outer rim
            var dotColor = (_theme == 0) ? _tickColor : _minColor;
            dc.setColor(dotColor, dotColor);
            for (var k = 0; k < 12; k++) {
                dc.fillCircle(_geo.fiveDotX[k], _geo.fiveDotY[k], 1);
            }
        }
    }

    function drawOrbitTracks(dc) {
        dc.setColor(_hourColor, Graphics.COLOR_TRANSPARENT);
        for (var h = 0; h < 36; h++) {
            dc.drawPoint(_geo.hourTrackX[h], _geo.hourTrackY[h]);
        }
        dc.setColor(_minColor, Graphics.COLOR_TRANSPARENT);
        for (var m = 0; m < 60; m++) {
            dc.drawPoint(_geo.minTrackX[m], _geo.minTrackY[m]);
        }
    }

    // Placed strictly in collision-minimized quiet chords between the celestial bodies
    function drawDataOverlay(dc, currentMinute) {
        var greg = Gregorian.info(Time.now(), Time.FORMAT_SHORT);
        var dateStr = getDayCode(greg.day_of_week) + " " + greg.day.format("%02d");
        var batStr = readBatteryPct(currentMinute).format("%d") + "%";

        var textColor = (_dialBg == C_WHITE) ? C_BLACK : C_WHITE;

        // Top quiet zone (y=79..84): clear between Hour inner edge (68) and Sun top (96)
        MiniFont.drawCentered(dc, dateStr, _cx, 79, 1, 1, textColor);

        // Bottom quiet zone (y=124..129): clear between Sun bottom (112) and Hour inner edge (140)
        MiniFont.drawCentered(dc, batStr, _cx, 124, 1, 1, textColor);

        // Optional live Heart Rate (y=160..165): calm outer-bottom pocket
        if (_dataOverlay == 2) {
            var hrStr = readHeartRateString();
            MiniFont.drawCentered(dc, hrStr, _cx, 160, 1, 1, textColor);
        }
    }
}
