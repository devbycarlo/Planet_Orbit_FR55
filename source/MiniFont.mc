using Toybox.Graphics;

// Zero-asset 5-row proportional pixel font for crisp cardinal chapter markers (60/15/30/45)
// and optional subtle Orbit + Data overlays (date, battery, heart rate).
module MiniFont {
container fr55

    function getGlyph(ch) {
        switch (ch) {
            case '0': return [3, 7, 5, 5, 5, 7];
            case '1': return [3, 2, 6, 2, 2, 7];
            case '2': return [3, 7, 1, 7, 4, 7];
            case '3': return [3, 7, 1, 7, 1, 7];
            case '4': return [3, 5, 5, 7, 1, 1];
            case '5': return [3, 7, 4, 7, 1, 7];
            case '6': return [3, 7, 4, 7, 5, 7];
            case '7': return [3, 7, 1, 1, 2, 2];
            case '8': return [3, 7, 5, 7, 5, 7];
            case '9': return [3, 7, 5, 7, 1, 7];

            case 'A': return [3, 2, 5, 7, 5, 5];
            case 'B': return [3, 6, 5, 6, 5, 6];
            case 'E': return [3, 7, 4, 6, 4, 7];
            case 'F': return [3, 7, 4, 6, 4, 4];
            case 'H': return [3, 5, 5, 7, 5, 5];
            case 'M': return [5, 17, 27, 21, 17, 17];
            case 'O': return [3, 7, 5, 5, 5, 7];
            case 'P': return [3, 7, 5, 7, 4, 4];
            case 'R': return [3, 6, 5, 6, 5, 5];
            case 'S': return [3, 7, 4, 7, 1, 7];
            case 'T': return [3, 7, 2, 2, 2, 2];
            case 'U': return [3, 5, 5, 5, 5, 7];
            case 'W': return [5, 17, 17, 21, 27, 17];

            case '.': return [1, 0, 0, 0, 0, 1];
            case '-': return [3, 0, 0, 7, 0, 0];
            case '%': return [3, 5, 1, 2, 4, 5];
            case ' ': return [2, 0, 0, 0, 0, 0];
            default:  return [2, 0, 0, 0, 0, 0];
        }
    }

    function measureWidth(text, scale, gap) {
        var chars = text.toCharArray();
        var count = chars.size();
        if (count == 0) {
            return 0;
        }
        var total = 0;
        for (var i = 0; i < count; i++) {
            var g = getGlyph(chars[i]);
            total += g[0] * scale;
            if (i < count - 1) {
                total += gap;
            }
        }
        return total;
    }

    function drawCentered(dc, text, cx, y, scale, gap, color) {
        var w = measureWidth(text, scale, gap);
        var cursorX = cx - (w / 2);

        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        var chars = text.toCharArray();
        var count = chars.size();

        for (var i = 0; i < count; i++) {
            var g = getGlyph(chars[i]);
            var gw = g[0];
            for (var r = 0; r < 5; r++) {
                var bits = g[r + 1];
                if (bits == 0) {
                    continue;
                }
                var c = 0;
                while (c < gw) {
                    var mask = 1 << (gw - 1 - c);
                    if ((bits & mask) != 0) {
                        var runStart = c;
                        while (c < gw && ((bits & (1 << (gw - 1 - c))) != 0)) {
                            c++;
                        }
                        dc.fillRectangle(
                            cursorX + (runStart * scale),
                            y + (r * scale),
                            (c - runStart) * scale,
                            scale
                        );
                    } else {
                        c++;
                    }
                }
            }
            cursorX += (gw * scale) + gap;
        }
    }
}
