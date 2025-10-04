using Toybox.Graphics as Gfx;
using Toybox.Lang as Lang;
using Toybox.System as System;
using Toybox.Math as Math;
using Toybox.WatchUi as WatchUi;

class MyTimeTrackView extends WatchUi.View {
    const LABEL_INTERVAL = "Interval";
    const LABEL_HEART_RATE = "Heart Rate";
    const LABEL_TOTAL = "Total";
    const LABEL_PLACEHOLDER = "--";
    const LABEL_PAUSED = "Paused";

    var _session;
    var _timerService;
    var _persistence;
    var _hrService;
    var _width;
    var _height;

    function initialize() {
        WatchUi.View.initialize();
        _session = null;
        _timerService = null;
        _persistence = null;
        _hrService = null;
        _width = 0;
        _height = 0;
    }

    function bindServices(session, timerService, hrService, persistence) {
        _session = session;
        _timerService = timerService;
        _hrService = hrService;
        _persistence = persistence;
    }

    function onLayout(dc) {
        _width = dc.getWidth();
        _height = dc.getHeight();
        System.println("View:onLayout dimensions=" + _width + "x" + _height);
    }

    function onUpdate(dc) {
        if (_session == null || _timerService == null || _hrService == null || _persistence == null) {
            System.println("MyTimeTrackView:onUpdate missing services");
            return;
        }

        dc.setColor(Gfx.COLOR_WHITE, Gfx.COLOR_BLACK);
        dc.clear();

        var centerX = _width / 2;

        dc.drawText(centerX, 40, Gfx.FONT_SMALL, LABEL_INTERVAL, Gfx.TEXT_JUSTIFY_CENTER);

        var intervalText = _persistence.formatStopwatch(_timerService.getIntervalElapsedMs());
        dc.drawText(centerX, 80, Gfx.FONT_LARGE, intervalText, Gfx.TEXT_JUSTIFY_CENTER);
        System.println("View:intervalValue=" + intervalText);

        dc.drawText(centerX, 150, Gfx.FONT_SMALL, LABEL_HEART_RATE, Gfx.TEXT_JUSTIFY_CENTER);

        var hrDisplay = LABEL_PLACEHOLDER;
        var hrValue = _hrService != null ? _hrService.getValue() : null;
        System.println("View:hrRaw=" + hrValue);
        if (hrValue != null) {
            var bpm = hrValue;
            if (bpm has :toNumber) {
                bpm = bpm.toNumber();
            } else if (bpm has :toLong) {
                bpm = bpm.toLong();
            } else if (bpm has :toFloat) {
                bpm = bpm.toFloat();
            }

            if (Math has :round) {
                var rounded = Math.round(bpm);
                if (rounded != null) {
                    bpm = rounded;
                }
            }

            if (bpm has :toLong) {
                bpm = bpm.toLong();
            } else if (bpm has :toNumber) {
                bpm = bpm.toNumber();
            }

            try {
                hrDisplay = (bpm + "");
            } catch (exHr) {
                System.println("View:hrValue format failed");
                exHr.printStackTrace();
                hrDisplay = LABEL_PLACEHOLDER;
            }
        } else {
            System.println("View:hrValue placeholder");
        }
        System.println("View:hrValue=" + hrDisplay);
        dc.drawText(centerX, 190, Gfx.FONT_LARGE, hrDisplay, Gfx.TEXT_JUSTIFY_CENTER);

        dc.drawText(centerX, 260, Gfx.FONT_SMALL, LABEL_TOTAL, Gfx.TEXT_JUSTIFY_CENTER);

        var totalText = _persistence.formatTotal(_timerService.getTotalElapsedMs());
        dc.drawText(centerX, 300, Gfx.FONT_LARGE, totalText, Gfx.TEXT_JUSTIFY_CENTER);
        System.println("View:totalValue=" + totalText);

        if (_timerService.isPaused() && _timerService.isRunning()) {
            drawPauseOverlay(dc);
        }
    }

    function drawPauseOverlay(dc) {
        var width = dc.getWidth();
        var height = dc.getHeight();
        dc.setColor(Gfx.COLOR_WHITE, Gfx.COLOR_TRANSPARENT);
        dc.drawText(width / 2, height / 2, Gfx.FONT_SMALL, LABEL_PAUSED, Gfx.TEXT_JUSTIFY_CENTER);
        drawPauseBar(dc, width, height);
    }

    function drawPauseBar(dc, width, height) {
        var barHeight = 40;
        var barWidth = 14;
        var gap = 12;
        var top = height / 2 - barHeight;
        var leftBarX = (width / 2) - gap - barWidth;
        var rightBarX = (width / 2) + gap;

        drawFilledRectangle(dc, leftBarX, top, barWidth, barHeight * 2);
        drawFilledRectangle(dc, rightBarX, top, barWidth, barHeight * 2);
    }

    function drawFilledRectangle(dc, x, y, w, h) {
        if (dc == null) {
            return;
        }

        try {
            dc.setColor(Gfx.COLOR_WHITE, Gfx.COLOR_TRANSPARENT);
            dc.drawRectangle(x, y, w, h);
            dc.fillRectangle(x, y, w, h);
        } catch (exFill) {
            exFill.printStackTrace();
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

