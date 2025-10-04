using Toybox.System as Sys;
using Toybox.System as System;
using Toybox.WatchUi as WatchUi;
using Toybox.Timer as Timer;

module Services {
    //! Handles timer progression and interaction with the activity recorder.
    class TimerService {
        var _session;
        var _persistence;
        var _timer;
        var _tickCallback;
        var _isRunning;
        var _holdRecordingError;

        function initialize(options) {
            if (options != null) {
                var sessionCandidate = options.get(:sessionState);
                if (sessionCandidate != null) {
                    _session = sessionCandidate;
                }

                var persistenceCandidate = options.get(:persistence);
                if (persistenceCandidate != null) {
                    _persistence = persistenceCandidate;
                }

                var tickCandidate = options.get(:onTick);
                if (tickCandidate != null) {
                    _tickCallback = tickCandidate;
                }
            }

            if (_timer == null) {
                if (Sys has :getTimer) {
                    _timer = Sys.getTimer();
                }

                if (_timer == null || !(_timer has :start)) {
                    System.println("TimerService:initialize using Timer.Timer fallback");
                    _timer = new Timer.Timer();
                }
            }

            _isRunning = false;
            _holdRecordingError = false;
        }

        function start() {
            System.println("TimerService:start called");
            if (_isRunning) {
                System.println("TimerService:start ignored; already running");
                return;
            }

            if (_persistence != null) {
                if (!_persistence.startRecording()) {
                    System.println("TimerService:startRecording unavailable; continuing without recording");
                    _holdRecordingError = false;
                }
            }

            _session.elapsedMs = 0;
            _session.intervalElapsedMs = 0;
            _session.isPaused = false;
            _isRunning = true;

            if (_timer == null || !(_timer has :start)) {
                System.println("TimerService:start unable to schedule timer");
                _isRunning = false;
                return;
            }

            System.println("TimerService:start scheduling timer");
            _timer.start(method(:onTick), 1000, true);
            notifyTick();
        }

        function onTick() {
            if (!_isRunning) {
                System.println("TimerService:onTick called while not running");
                return;
            }

            if (!_session.isPaused) {
                _session.elapsedMs += 1000;
                _session.intervalElapsedMs += 1000;
            } else {
                System.println("TimerService:onTick skipped due to pause");
            }

            notifyTick();
        }

        function notifyTick() {
            if (_tickCallback != null) {
                _tickCallback.invoke();
            } else {
                WatchUi.requestUpdate();
            }
        }

        function togglePause() {
            if (!_isRunning) {
                return false;
            }

            _session.isPaused = !_session.isPaused;

            notifyTick();
            return _session.isPaused;
        }

        function isPaused() {
            return _session.isPaused;
        }

        function isRunning() {
            return _isRunning;
        }

        function recordInterval() {
            if (!_isRunning) {
                return false;
            }

            if (_session.intervalElapsedMs < 1000) {
                return false;
            }

            var duration = _session.intervalElapsedMs;
            _session.appendInterval(duration);
            _session.intervalElapsedMs = 0;
            if (_persistence != null) {
                _persistence.recordInterval(duration);
            }
            notifyTick();
            return true;
        }

        function endActivity(includeCurrentInterval) {
            if (!_isRunning) {
                return;
            }

            if (includeCurrentInterval) {
                var duration = _session.intervalElapsedMs;
                if (duration > 0) {
                    _session.appendInterval(duration);
                    _session.intervalElapsedMs = 0;
                    if (_persistence != null && duration >= 1000) {
                        _persistence.recordInterval(duration);
                    }
                }
            }

            _isRunning = false;
            if (_timer != null && (_timer has :stop)) {
                _timer.stop();
            }
            if (_persistence != null) {
                _persistence.stopAndSave(_session);
            }
        }

        function getTotalElapsedMs() {
            return _session.elapsedMs;
        }

        function getIntervalElapsedMs() {
            return _session.intervalElapsedMs;
        }

        function getRecordingError() {
            return _holdRecordingError;
        }
    }
}
