using Toybox.Math;

// Precomputes circular tick coordinates and stippled orbit dots once in onLayout()
// so every onUpdate() executes cleanly with minimal battery and watchdog cost.
container fr55
class OrbitGeometry {

    const TICK_COUNT = 60;

    var _cx = 104;
    var _cy = 104;

    // Radius configuration (set before calling computeAll())
    var rDial = 84;
    var rMinorOut = 93;
    var rMajorOut = 97;
    var rCardOut = 100;
    var rConceptMinorOut = 88;
    var rConceptMajorOut = 90;
    var rConceptCardOut = 87;
    var rHourNum = 91;
    var rFiveDot = 99;
    var rFiveNum = 97;
    var rHourOrbit = 42;
    var rMinOrbit = 73;

    // 60 chapter-ring tick line endpoints
    var tickX0;
    var tickY0;
    var tickX1;
    var tickY1;
    // Shorter outer endpoints for the concept ring (leaves room for 5-min numerals)
    var conceptTickX1;
    var conceptTickY1;
    // Short cardinal tick endpoints for 12/3/6/9 when hour numerals are present
    var cardTickX1;
    var cardTickY1;
    // Hour numeral centers at 12/3/6/9 (inner ring)
    var hourNumX;
    var hourNumY;

    // Outer 5-min accent dot positions (12 points)
    var fiveDotX;
    var fiveDotY;

    // Outer 5-min numeral center positions (12 points: 60, 5, 10, ..., 55)
    var fiveNumX;
    var fiveNumY;

    // Dotted orbit ring points for hour (36 dots @ 10 deg) and minute (60 dots @ 6 deg)
    var hourTrackX;
    var hourTrackY;
    var minTrackX;
    var minTrackY;

    function setup(cx, cy) {
        _cx = cx;
        _cy = cy;

        tickX0 = new [TICK_COUNT];
        tickY0 = new [TICK_COUNT];
        tickX1 = new [TICK_COUNT];
        tickY1 = new [TICK_COUNT];
        conceptTickX1 = new [TICK_COUNT];
        conceptTickY1 = new [TICK_COUNT];
        cardTickX1 = new [TICK_COUNT];
        cardTickY1 = new [TICK_COUNT];
        hourNumX = new [12];
        hourNumY = new [12];

        fiveDotX = new [12];
        fiveDotY = new [12];
        fiveNumX = new [12];
        fiveNumY = new [12];

        hourTrackX = new [36];
        hourTrackY = new [36];

        minTrackX = new [60];
        minTrackY = new [60];
    }

    function computeAll() {
        for (var i = 0; i < TICK_COUNT; i++) {
            var rad = (i * Math.PI / 30.0) - (Math.PI / 2.0);
            var cosA = Math.cos(rad);
            var sinA = Math.sin(rad);

            var rOut = rMinorOut;
            var rConceptOut = rConceptMinorOut;
            if ((i % 15) == 0) {
                rOut = rCardOut;
                rConceptOut = rConceptMajorOut;
            } else if ((i % 5) == 0) {
                rOut = rMajorOut;
                rConceptOut = rConceptMajorOut;
            }

            tickX0[i] = Math.round(_cx + (cosA * rDial)).toNumber();
            tickY0[i] = Math.round(_cy + (sinA * rDial)).toNumber();
            tickX1[i] = Math.round(_cx + (cosA * rOut)).toNumber();
            tickY1[i] = Math.round(_cy + (sinA * rOut)).toNumber();
            conceptTickX1[i] = Math.round(_cx + (cosA * rConceptOut)).toNumber();
            conceptTickY1[i] = Math.round(_cy + (sinA * rConceptOut)).toNumber();
            cardTickX1[i] = Math.round(_cx + (cosA * rConceptCardOut)).toNumber();
            cardTickY1[i] = Math.round(_cy + (sinA * rConceptCardOut)).toNumber();

            if ((i % 5) == 0) {
                var idx = i / 5;
                fiveDotX[idx] = Math.round(_cx + (cosA * rFiveDot)).toNumber();
                fiveDotY[idx] = Math.round(_cy + (sinA * rFiveDot)).toNumber();
                fiveNumX[idx] = Math.round(_cx + (cosA * rFiveNum)).toNumber();
                fiveNumY[idx] = Math.round(_cy + (sinA * rFiveNum)).toNumber();
            }
            if ((i % 15) == 0) {
                var hIdx = i / 15;
                hourNumX[hIdx] = Math.round(_cx + (cosA * rHourNum)).toNumber();
                hourNumY[hIdx] = Math.round(_cy + (sinA * rHourNum)).toNumber();
            }
        }

        // Precompute stippled hour track (36 points)
        for (var h = 0; h < 36; h++) {
            var hRad = (h * Math.PI / 18.0) - (Math.PI / 2.0);
            hourTrackX[h] = Math.round(_cx + (Math.cos(hRad) * rHourOrbit)).toNumber();
            hourTrackY[h] = Math.round(_cy + (Math.sin(hRad) * rHourOrbit)).toNumber();
        }

        // Precompute stippled minute track (60 points)
        for (var m = 0; m < 60; m++) {
            var mRad = (m * Math.PI / 30.0) - (Math.PI / 2.0);
            minTrackX[m] = Math.round(_cx + (Math.cos(mRad) * rMinOrbit)).toNumber();
            minTrackY[m] = Math.round(_cy + (Math.sin(mRad) * rMinOrbit)).toNumber();
        }
    }

    function pointOnOrbit(radius, angleRad) {
        return [
            Math.round(_cx + (Math.cos(angleRad) * radius)).toNumber(),
            Math.round(_cy + (Math.sin(angleRad) * radius)).toNumber()
        ];
    }
}
