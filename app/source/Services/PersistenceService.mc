using Toybox.ActivityRecording as ActRec;
using Toybox.Activity as Activity;
using Toybox.Lang as Lang;
using Toybox.System as System;

module Services {
    //! Coordinates ActivityRecording persistence and shared formatting helpers.
    class PersistenceService {
        function padNumber(value, width) {
            var text = value.toNumber().toString();
            while (text.length() < width) {
                text = "0" + text;
            }
            return text;
        }

        var _recording;

        function initialize() {
            System.println("PersistenceService:init begin");
            _recording = null;
            System.println("PersistenceService:init end");
        }

        function startRecording() {
            System.println("PersistenceService:startRecording bypassed (simulator)");
            return true;
        }
/*
        function pauseRecording() {
            if (_recording == null) {
                return;
            }

            try {
                _recording.pause();
            } catch (exPause) {
            }
        }

        function resumeRecording() {
            if (_recording == null) {
                return;
            }

            try {
                _recording.resume();
            } catch (exResume) {
            }
        }
*/
        function recordInterval(durationMs) {
            if (_recording == null) {
                return;
            }

            try {
                var lapMethod = _recording.method(:lap);
                if (lapMethod != null) {
                    lapMethod.invoke();
                } else {
                    var addLap = _recording.method(:addLap);
                    if (addLap != null) {
                        addLap.invoke();
                    }
                }
            } catch (exLap) {
            }
        }

        function stopAndSave(session) {
            if (_recording == null) {
                return;
            }

            try {
                _recording.stop();
            } catch (exStop) {
            }

            try {
                _recording.save();
            } catch (exSave) {
            }

            _recording = null;
        }

        function formatStopwatch(ms) {
            var totalSeconds = (ms / 1000).toNumber();
            var hours = (totalSeconds / 3600).toNumber();
            var minutes = ((totalSeconds % 3600) / 60).toNumber();
            var seconds = (totalSeconds % 60).toNumber();

            if (hours > 0) {
                return padNumber(hours, 1) + ":" + padNumber(minutes, 2) + ":" + padNumber(seconds, 2);
            }

            return padNumber(minutes, 2) + ":" + padNumber(seconds, 2);
        }

        function formatTotal(ms) {
            var totalSeconds = (ms / 1000).toNumber();
            var hours = (totalSeconds / 3600).toNumber();
            var minutes = ((totalSeconds % 3600) / 60).toNumber();
            var seconds = (totalSeconds % 60).toNumber();
            return padNumber(hours, 2) + ":" + padNumber(minutes, 2) + ":" + padNumber(seconds, 2);
        }
    }
}






