using Toybox.Math;

// Precomputes circular tick coordinates and stippled orbit dots once in onLayout()
// so every onUpdate() executes cleanly with minimal battery and watchdog cost.
class OrbitGeometry {

    const TICK_COUNT = 60;

    var _cx = 104;
    var _cy = 104;
    var _rDial;
    var _rMinorOut;
    var _rMajorOut;
    var _rCardOut;
    var _rConceptMinorOut;
    var _rConceptMajorOut;
    var _rFiveDot;
    var _rFiveNum;
    var _rHourOrbit;
    var _rMinOrbit;

    // 60 chapter-ring tick line endpoints
    var tickX0;
    var tickY0;
    var tickX1;
    var tickY1;
    // Shorter outer endpoints for the concept ring (leaves room for 5-min numerals)
    var conceptTickX1;
    var conceptTickY1;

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

    function setup(cx, cy, rDial, rMinorOut, rMajorOut, rCardOut, rConceptMinorOut, rConceptMajorOut, rFiveDot) {
        _cx = cx;
        _cy = cy;
        _rDial = rDial;
        _rMinorOut = rMinorOut;
        _rMajorOut = _rMajorOut;
        _rCardOut = rCardOut;
        _rConceptMinorOut = rConceptMinorOut;
        _rConceptMajorOut = rConceptMajorOut;
        _rFiveDot = rFiveDot;
    }

    function initialize2(rFiveNum, rHourOrbit, rMinOrbit) {
        _rFiveNum = rFiveNum;
        _rHourOrbit = rHourOrbit;
        _rMinOrbit = rMinOrbit;
    }

    function compute() {
        tickX0 = new [TICK_COUNT];
        tickY0 = new [TICK_COUNT];
        tickX1 = new [TICK_COUNT];
        tickY1 = new [TICK_COUNT];
        conceptTickX1 = new [TICK_COUNT];
        conceptTickY1 = new [TICK_COUNT];

        fiveDotX = new [12];
        fiveDotY = new [12];
        fiveNumX = new [12];
        fiveNumY = new [12];

        for (var i = 0; i < TICK_COUNT; i++) {
            var rad = (i * Math.PI / 30.0) - (Math.PI / 2.0);
            var cosA = Math.cos(rad);
            var sinA = Math.sin(rad);

            var rOut = _rMinorOut;
            var rConceptOut = _rConceptMinorOut;
            if ((i % 15) == 0) {
                rOut = _rCardOut;
                rConceptOut = _rConceptMajorOut;
            } else if ((i % 5) == 0) {
                rOut = _rMajorOut;
                rConceptOut = _rConceptMajorOut;
            }

            tickX0[i] = Math.round(_cx + (cosA * _rDial)).toNumber();
            tickY0[i] = Math.round(_cy + (sinA * _rDial)).toNumber();
            tickX1[i] = Math.round(_cx + (cosA * rOut)).toNumber();
            tickY1[i] = Math.round(_cy + (sinA * rOut)).toNumber();
            conceptTickX1[i] = Math.round(_cx + (cosA * rConceptOut)).toNumber();
            conceptTickY1[i] = Math.round(_cy + (sinA * rConceptOut)).toNumber();

            if ((i % 5) == 0) {
                var idx = i / 5;
                fiveDotX[idx] = Math.round(_cx + (cosA * _rFiveDot)).toNumber();
                fiveDotY[idx] = Math.round(_cy + (sinA * _rFiveDot)).toNumber();
                fiveNumX[idx] = Math.round(_cx + (cosA * _rFiveNum)).toNumber();
                fiveNumY[idx] = Math.round(_cy + (sinA * _rFiveNum)).toNumber();
            }
        }

        // Precompute stippled hour track (36 points)
        hourTrackX = new [36];
        hourTrackY = new [36];
        for (var h = 0; h < 36; h++) {
            var hRad = (h * Math.PI / 18.0) - (Math.PI / 2.0);
            hourTrackX[h] = Math.round(_cx + (Math.cos(hRad) * _rHourOrbit)).toNumber();
            hourTrackY[h] = Math.round(_cy + (Math.sin(hRad) * _rHourOrbit)).toNumber();
        }

        // Precompute stippled minute track (60 points)
        minTrackX = new [60];
        minTrackY = new [60];
        for (var m = 0; m < 60; m++) {
            var mRad = (m * Math.PI / 30.0) - (Math.PI / 2.0);
            minTrackX[m] = Math.round(_cx + (Math.cos(mRad) * _rMinOrbit)).toNumber();
            minTrackY[m] = Math.round(_cy + (Math.sin(mRad) * _rMinOrbit)).toNumber();
        }
    }

    function pointOnOrbit(radius, angleRad) {
        return [
            Math.round(_cx + (Math.cos(angleRad) * radius)).toNumber(),
            Math.round(_cy + (Math.sin(angleRad) * radius)).toNumber()
        ];
    }
}
