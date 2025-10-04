using Toybox.Sensor as Sensor;
using Toybox.Timer as Timer;
using Toybox.System as System;
using Toybox.WatchUi as WatchUi;
using Toybox.Lang as Lang;
using Toybox.Math as Math;

module Services {
    //! Collects heart rate samples while the activity is active.
    class HeartrateService {
        var _session;
        var _pollTimer;
        var _sensorsEnabled;
        var _dataListenerRegistered;
        var _isRunning;
        var _currentValue;

        function initialize(options) {
            if (options != null) {
                var sessionCandidate = options.get(:sessionState);
                if (sessionCandidate != null) {
                    _session = sessionCandidate;
                }
            }

            _pollTimer = null;
            _sensorsEnabled = false;
            _dataListenerRegistered = false;
            _isRunning = false;
            _currentValue = null;

            if (_session != null) {
                _session.hrValue = null;
            }
        }

        function start() {
            System.println("HeartrateService:start called");
            if (_session == null) {
                System.println("HeartrateService:start ignored (no session)");
                return;
            }

            if (_isRunning) {
                return;
            }

            _session.hrValue = null;
            enableSensorStream();
            startPolling();
            _isRunning = true;
        }

        function stop() {
            System.println("HeartrateService:stop called");
            if (_session == null) {
                return;
            }

            if (_pollTimer != null) {
                _pollTimer.stop();
                _pollTimer = null;
            }

            disableSensorStream();
            _isRunning = false;
            _currentValue = null;
            _session.hrValue = null;
        }

        function startPolling() {
            if (_pollTimer != null) {
                return;
            }

            _pollTimer = new Timer.Timer();
            _pollTimer.start(method(:pollHeartRate), 2000, true);
        }

        function enableSensorStream() {
            if (!_sensorsEnabled) {
                try {
                    if (Sensor has :setEnabledSensors) {
                        var sensors = [];
                        if (Sensor has :SENSOR_HEARTRATE) {
                            sensors.add(Sensor.SENSOR_HEARTRATE);
                        }
                        if (Sensor has :SENSOR_ONBOARD_HEARTRATE) {
                            sensors.add(Sensor.SENSOR_ONBOARD_HEARTRATE);
                        }

                        if (sensors.size() > 0) {
                            Sensor.setEnabledSensors(sensors);
                        }
                    }

                    if (Sensor has :enableSensorEvents) {
                        Sensor.enableSensorEvents(method(:onSensorInfo));
                    }

                    _sensorsEnabled = true;
                } catch (exEnable) {
                    System.println("HeartrateService:enableSensorStream failed");
                    exEnable.printStackTrace();
                }
            }

            ensureHeartRateDataListener();
        }

        function disableSensorStream() {
            disableHeartRateDataListener();

            if (_sensorsEnabled) {
                try {
                    if (Sensor has :enableSensorEvents) {
                        Sensor.enableSensorEvents(null);
                    }

                    if (Sensor has :setEnabledSensors) {
                        Sensor.setEnabledSensors([]);
                    }
                } catch (exDisable) {
                    System.println("HeartrateService:disableSensorStream failed");
                    exDisable.printStackTrace();
                }

                _sensorsEnabled = false;
            }

        }

        function ensureHeartRateDataListener() {
            if (_dataListenerRegistered) {
                return;
            }

            if (!(Sensor has :registerSensorDataListener)) {
                return;
            }

            try {
                var options = {
                    :period => 1,
                    :heartRate => {
                        :enabled => true
                    },
                    :heartBeatIntervals => {
                        :enabled => true
                    }
                };

                if (Sensor has :SENSOR_HEARTRATE || Sensor has :SENSOR_ONBOARD_HEARTRATE) {
                    var sensorTypes = [];
                    if (Sensor has :SENSOR_HEARTRATE) {
                        sensorTypes.add(Sensor.SENSOR_HEARTRATE);
                    }
                    if (Sensor has :SENSOR_ONBOARD_HEARTRATE) {
                        sensorTypes.add(Sensor.SENSOR_ONBOARD_HEARTRATE);
                    }

                    if (sensorTypes.size() > 0) {
                        options.put(:sensorTypes, sensorTypes);
                    }
                }
                Sensor.registerSensorDataListener(method(:onSensorData), options);
                _dataListenerRegistered = true;
            } catch (exRegister) {
                System.println("HeartrateService:ensureHeartRateDataListener failed");
                exRegister.printStackTrace();
            }
        }

        function disableHeartRateDataListener() {
            if (!_dataListenerRegistered) {
                return;
            }

            if (!(Sensor has :unregisterSensorDataListener)) {
                _dataListenerRegistered = false;
                return;
            }

            try {
                Sensor.unregisterSensorDataListener();
            } catch (exUnregister) {
                System.println("HeartrateService:disableHeartRateDataListener failed");
                exUnregister.printStackTrace();
            }

            _dataListenerRegistered = false;
        }

        function onSensorInfo(info as Sensor.Info) as Void {
            if (info != null) {
                updateHeartRate(info.heartRate);
            }
        }

        function onSensorData(sensorData as Sensor.SensorData) as Void {
            if (sensorData != null) {
                try {
                    var handled = false;

                    if (sensorData has :heartRate) {
                        handled = updateHeartRate(sensorData.heartRate);
                    }

                    if (!handled && sensorData has :heartRateData) {
                        var hrData = sensorData.heartRateData;
                        if (hrData != null) {
                            handled = updateHeartRate(hrData);

                            if (!handled && hrData has :heartRate) {
                                handled = updateHeartRate(hrData.heartRate);
                            }

                            if (!handled && hrData has :heartBeatIntervals) {
                                var intervals = hrData.heartBeatIntervals;
                                if (intervals != null && intervals instanceof Lang.Array && intervals.size() > 0) {
                                    var lastIndex = intervals.size() - 1;
                                    var intervalMs = intervals[lastIndex];
                                    if (intervalMs instanceof Lang.Number && intervalMs > 0) {
                                        if (intervalMs has :toFloat) {
                                            intervalMs = intervalMs.toFloat();
                                        } else if (intervalMs has :toDouble) {
                                            intervalMs = intervalMs.toDouble();
                                        }

                                        if (intervalMs instanceof Lang.Number && intervalMs > 0) {
                                            var bpm = 60000.0 / (intervalMs * 1.0);
                                            updateHeartRate(bpm);
                                        }
                                    }
                                }
                            }
                        }
                    }
                } catch (exSensorData) {
                    System.println("HeartrateService:onSensorData exception");
                    exSensorData.printStackTrace();
                }
            }
        }

        function onHeartRateData(sample) as Void {
            if (sample == null) {
                return;
            }

            try {
                if (sample has :heartRate) {
                    updateHeartRate(sample.heartRate);
                }
            } catch (exSample) {
                System.println("HeartrateService:onHeartRateData exception");
                exSample.printStackTrace();
            }
        }

        function pollHeartRate() as Void {
            if (_session == null) {
                return;
            }

            try {
                if (Sensor has :getInfo) {
                    var info = Sensor.getInfo();
                    if (info != null && info has :heartRate) {
                        updateHeartRate(info.heartRate);
                        return;
                    }
                }

                System.println("HeartrateService: poll no data");
            } catch (exSensor) {
                System.println("HeartrateService: sensor access failed");
                exSensor.printStackTrace();
            }
        }

        function updateHeartRate(rawValue) {
            if (_session == null) {
                return false;
            }

            var bpm = _extractHeartRate(rawValue);
            if (bpm == null) {
                return false;
            }

            if (!(bpm instanceof Lang.Number) && bpm has :toNumber) {
                bpm = bpm.toNumber();
            }

            if (!(bpm instanceof Lang.Number)) {
                return false;
            }

            if (bpm has :toLong) {
                bpm = bpm.toLong();
            } else if (Math has :round) {
                var rounded = Math.round(bpm);
                if (rounded != null) {
                    if (rounded has :toLong) {
                        bpm = rounded.toLong();
                    } else if (rounded instanceof Lang.Number) {
                        bpm = rounded;
                    }
                }
            }

            var previous = null;
            if (_session has :hrValue) {
                previous = _session.hrValue;
            }

            _currentValue = bpm;
            _session.hrValue = bpm;
            System.println("HeartrateService:updateHeartRate=" + bpm);

            if (WatchUi has :requestUpdate) {
                if (previous == null || previous != bpm) {
                    WatchUi.requestUpdate();
                }
            }

            return true;
        }


        function isRunning() {
            return _isRunning;
        }

        function getValue() {
            if (_currentValue != null) {
                return _currentValue;
            }

            if (_session == null) {
                return null;
            }

            return _session.hrValue;
        }

        function _extractHeartRate(data) {
            if (data == null) {
                return null;
            }

            var bpm = data;

            if (bpm has :heartRate && bpm.heartRate != null) {
                bpm = bpm.heartRate;
            } else if (bpm has :current && bpm.current != null) {
                bpm = bpm.current;
            } else if (bpm has :last && bpm.last != null) {
                bpm = bpm.last;
            } else if (bpm has :average && bpm.average != null) {
                bpm = bpm.average;
            }

            if (!(bpm instanceof Lang.Number)) {
                return null;
            }

            if (bpm has :toLong) {
                bpm = bpm.toLong();
            } else if (bpm has :toNumber) {
                bpm = bpm.toNumber();
            }

            return bpm;
        }
    }
}

