using Toybox.Lang;
using Toybox.Time as Time;
using Toybox.System as System;

module Models {
    //! Represents a recorded interval during the session.
    class Interval {
        var index;
        var duration; // milliseconds
        var timestamp; // epoch seconds when interval ended

        function initialize(options) {
            if (options != null && options instanceof Lang.Dictionary) {
                index = options.get(:index);
                duration = options.get(:duration);
                timestamp = options.get(:timestamp);
            }
        }
    }

    //! Aggregates the state of the current session.
    class SessionState {
        var startTimestamp;
        var elapsedMs;
        var intervalElapsedMs;
        var isPaused;
        var intervals;
        var hrValue;
        var totalIntervals;

        function initialize() {
            System.println("SessionState:init begin");
            startTimestamp = Time.now();
            System.println("SessionState:after Time.now");
            elapsedMs = 0;
            intervalElapsedMs = 0;
            isPaused = true;
            intervals = [];
            hrValue = null;
            totalIntervals = 0;
            System.println("SessionState:init end");
        }
        function resetIntervals() {
            intervals.clear();
            totalIntervals = 0;
        }

        function appendInterval(durationMs) {
            var interval = new Interval({
                :index => totalIntervals + 1,
                :duration => durationMs,
                :timestamp => Time.now()
            });
            intervals.add(interval);
            totalIntervals += 1;
        }

        function lastIntervalDuration() {
            if (intervals == null || !(intervals instanceof Array)) {
                return null;
            }
            
            var size = intervals.size();
            if (size == 0) {
                return null;
            }
            
                        var lastInterval = intervals[size - 1];
            if (lastInterval == null || !(lastInterval instanceof Interval)) {
                return null;
            }

            return lastInterval.duration;
        }
    }
}


