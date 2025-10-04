using Toybox.Application as App;
using Toybox.Attention as Attention;
using Toybox.WatchUi as WatchUi;
using Toybox.System as System;

using Models;
using Services;
using Rez;

class MyTimeTrackDelegate extends WatchUi.BehaviorDelegate {
    static const STATE_PRE = 0;
    static const STATE_ACTIVE = 1;
    static const STATE_PAUSED = 2;
    static const STATE_SUMMARY = 3;

    var _view;
    var _summaryView;
    var _session;
    var _timerService;
    var _hrService;
    var _persistence;
    var _startHoldTriggered;
    var _state;

    function initialize(options) {
        System.println("Delegate:init begin");
        WatchUi.BehaviorDelegate.initialize();
        _view = options.get(:view);
        System.println("Delegate:view assigned");
        _summaryView = options.get(:summaryView);
        System.println("Delegate:summaryView assigned");
        _session = options.get(:session);
        System.println("Delegate:session assigned");
        _timerService = options.get(:timerService);
        System.println("Delegate:timerService assigned");
        _hrService = options.get(:hrService);
        System.println("Delegate:hrService assigned");
        _persistence = options.get(:persistence);
        System.println("Delegate:persistence assigned");
        _startHoldTriggered = false;
        System.println("Delegate:init end");
        _state = STATE_PRE;
        _view.bindServices(_session, _timerService, _hrService, _persistence);
        System.println("Delegate:view bound");
        _summaryView.bindSession(_session, _persistence);
        System.println("Delegate:summary bound");
        System.println("Delegate:timerService.initialize begin");
        _timerService.initialize({
            :sessionState => _session,
            :persistence => _persistence,
            :onTick => method(:onTimerTick)
        });
        System.println("Delegate:timerService.initialize end");
        System.println("Delegate:hrService.initialize begin");
        _hrService.initialize({ :sessionState => _session });
        System.println("Delegate:hrService.initialize end");
        System.println("Delegate:persistence.initialize begin");
        _persistence.initialize();
        System.println("Delegate:persistence.initialize end");
    }

    function onEnterForeground() {
        applyKeyMask();
        if (_hrService != null && !_hrService.isRunning()) {
            _hrService.start();
        }
        WatchUi.requestUpdate();
    }

    function onExitForeground() {
        _hrService.stop();
    }

    function onTimerTick() {
        WatchUi.requestUpdate();
    }

    function onKey(evt) {
        var key = evt.getKey();
        var state = evt.getType();
        System.println("Delegate:onKey key=" + key + " state=" + state);
        if (isStartKey(key)) {
            System.println("Delegate:onKey detected start key");
            return handleStartKey(state);
        } else if (isBackKey(key)) {
            System.println("Delegate:onKey detected back key");
            return handleBackKey(state);
        }
        return true;
    }

    function handleStartKey(state) {
        System.println("Delegate:handleStartKey state=" + state);
        if (isPress(state)) {
            _startHoldTriggered = false;

            triggerVibration();
        } else if (isRelease(state)) {
            if (_startHoldTriggered) {
                return true;
            }
            handleStartShortPress();
        }
        return true;
    }

    function handleStartShortPress() {
        System.println("Delegate:handleStartShortPress state=" + _state);
        if (_state == STATE_PRE) {
            _timerService.start();
            if (_timerService.getRecordingError()) {
                WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
                return;
            }
            _hrService.start();
            _state = STATE_ACTIVE;
            return;
        }

        if (_state == STATE_SUMMARY) {
            exitSummary();
            return;
        }

        var paused = _timerService.togglePause();
        _state = paused ? STATE_PAUSED : STATE_ACTIVE;
        System.println("Delegate:handleStartShortPress toggled paused=" + paused);
    }

    function handleBackKey(state) {
        if (isPress(state)) {
            triggerVibration();
        } else if (isRelease(state)) {
            if (_state == STATE_SUMMARY) {
            } else if (_state == STATE_PAUSED) {
                System.println("Delegate:handleBackKey ending activity from pause");
                endActivity(true);
            } else if (_state == STATE_ACTIVE) {
                var recorded = _timerService.recordInterval();
                System.println("Delegate:handleBackKey recordInterval=" + recorded);
            }
        }
        return true;
    }


    function onHold(key) {
        System.println("Delegate:onHold key=" + key);

        var startKey = isStartKey(key);
        System.println("Delegate:onHold startKey=" + startKey + " state=" + _state);

        if (startKey && _state != STATE_SUMMARY) {
            _startHoldTriggered = true;
            System.println("Delegate:onHold ending activity");
            endActivity(true);
            return true;
        }

        System.println("Delegate:onHold returning false");
        return false;
    }

    function endActivity(forceInclude) {
        var includeCurrent = (_state == STATE_ACTIVE);
        if (forceInclude) {
            includeCurrent = true;
        }
        _timerService.endActivity(includeCurrent);
        _hrService.stop();
        _state = STATE_SUMMARY;
        WatchUi.pushView(_summaryView, self, WatchUi.SLIDE_LEFT);
        WatchUi.requestUpdate();
    }

    function exitSummary() {
        try {
            WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
        } catch (exPop) {
        }
        System.exit();
    }

    function triggerVibration() {
        if (!(Attention has :vibrate) || !(Attention has :VIBE_SHORT)) {
            return;
        }

        try {
            Attention.vibrate(Attention.VIBE_SHORT);
        } catch (ex) {
        }
    }


    function isStartKey(key) {
        if ((WatchUi has :KEY_START) && key == WatchUi.KEY_START) {
            return true;
        }
        if ((WatchUi has :KEY_ENTER) && key == WatchUi.KEY_ENTER) {
            return true;
        }
        if ((WatchUi has :KEY_SELECT) && key == WatchUi.KEY_SELECT) {
            return true;
        }
        if ((WatchUi has :KEY_LAP) && key == WatchUi.KEY_LAP) {
            return true;
        }
        return false;
    }

    function isBackKey(key) {
        if ((WatchUi has :KEY_BACK) && key == WatchUi.KEY_BACK) {
            return true;
        }
        if ((WatchUi has :KEY_ESC) && key == WatchUi.KEY_ESC) {
            return true;
        }
        if ((WatchUi has :KEY_CANCEL) && key == WatchUi.KEY_CANCEL) {
            return true;
        }
        return false;
    }

    function isPress(state) {
        if ((WatchUi has :KEY_PRESS) && state == WatchUi.KEY_PRESS) {
            return true;
        }
        if ((WatchUi has :KEY_DOWN) && state == WatchUi.KEY_DOWN) {
            return true;
        }
        return state == 1;
    }

    function isRelease(state) {
        if ((WatchUi has :KEY_RELEASE) && state == WatchUi.KEY_RELEASE) {
            return true;
        }
        if ((WatchUi has :KEY_UP) && state == WatchUi.KEY_UP) {
            return true;
        }
        return state == 2;
    }
    function applyKeyMask() {
        var view = WatchUi.getCurrentView();
        if (view != null) {
            var target = view;
            if (!(target has :setKeyMask) && (view has :size) && (view has :get) && view.size() > 0) {
                target = view.get(0);
            }

            if (!(target has :setKeyMask)) {
                return;
            }

            var mask = 0;
            if (WatchUi has :KEY_MASK_START) {
                mask |= WatchUi.KEY_MASK_START;
            } else if (WatchUi has :KEY_START) {
                mask |= WatchUi.KEY_START;
            }

            if (WatchUi has :KEY_MASK_BACK) {
                mask |= WatchUi.KEY_MASK_BACK;
            } else if (WatchUi has :KEY_BACK) {
                mask |= WatchUi.KEY_BACK;
            }

            if (mask == 0) {
                return;
            }

            try {
                var setter = target.method(:setKeyMask);
                if (setter != null) {
                    setter.invoke(mask);
                    System.println("Delegate:applyKeyMask set mask=" + mask);
                }
            } catch (exMask) {
                System.println("Delegate:applyKeyMask failed");
                exMask.printStackTrace();
            }
        }
    }
}





















