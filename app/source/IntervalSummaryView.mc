using Toybox.Graphics as Gfx;
using Toybox.Lang;
using Toybox.WatchUi as WatchUi;

class IntervalSummaryView extends WatchUi.View {
    const ROW_Y_START = 230;
    const ROW_HEIGHT = 26;

    var _session;
    var _persistence;

    function initialize() {
        WatchUi.View.initialize();
        _session = null;
        _persistence = null;
    }

    function bindSession(session, persistence) {
        _session = session;
        _persistence = persistence;
    }

    function onUpdate(dc) {
        if (_session == null || _persistence == null) {
            WatchUi.View.onUpdate(dc);
            return;
        }

        var width = dc.getWidth();
        var centerX = width / 2;

        dc.setColor(Gfx.COLOR_WHITE, Gfx.COLOR_BLACK);
        dc.clear();

        dc.drawText(centerX, 60, Gfx.FONT_MEDIUM, "Summary", Gfx.TEXT_JUSTIFY_CENTER);
        var totalText = _persistence.formatTotal(_session.elapsedMs);
        dc.drawText(centerX, 135, Gfx.FONT_MEDIUM, totalText, Gfx.TEXT_JUSTIFY_CENTER);

        dc.drawText(centerX, 185, Gfx.FONT_SMALL, "Intervals", Gfx.TEXT_JUSTIFY_CENTER);
        drawIntervals(dc, centerX);
    }

    function drawIntervals(dc, centerX) {
        if (_session == null) {
            dc.drawText(centerX, ROW_Y_START, Gfx.FONT_SMALL, "No intervals", Gfx.TEXT_JUSTIFY_CENTER);
            return;
        }

        var rawIntervals = _session.intervals;
        if (rawIntervals == null || !(rawIntervals instanceof Lang.Array)) {
            dc.drawText(centerX, ROW_Y_START, Gfx.FONT_SMALL, "No intervals", Gfx.TEXT_JUSTIFY_CENTER);
            return;
        }

        var intervals = rawIntervals as Lang.Array;
        var count = intervals.size();
        if (count == 0) {
            dc.drawText(centerX, ROW_Y_START, Gfx.FONT_SMALL, "No intervals", Gfx.TEXT_JUSTIFY_CENTER);
            return;
        }

        dc.setColor(Gfx.COLOR_WHITE, Gfx.COLOR_TRANSPARENT);

        var row = 0;
        while (row < count) {
            var entry = intervals[row];
            if (entry != null && (entry instanceof Models.Interval)) {
                var durationStr = _persistence.formatStopwatch(entry.duration);
                var line = "Lap " + entry.index + "  " + durationStr;
                dc.drawText(centerX, ROW_Y_START + (row * ROW_HEIGHT), Gfx.FONT_XTINY, line, Gfx.TEXT_JUSTIFY_CENTER);
            }
            row += 1;
        }
    }

    function onTap(type, position) { return true; }
    function onTouch(type, position, velocity) { return true; }
    function onSwipe(type) { return true; }
    function onSwipeComplete(direction) { return true; }
    function onGesture(type) { return true; }
    function onPan(state, position, velocity) { return true; }
    function onDrag(state, position, velocity) { return true; }
}

