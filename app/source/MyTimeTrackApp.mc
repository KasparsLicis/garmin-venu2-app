using Toybox.Application as App;
using Toybox.System as System;

using Models;
using Services;

(:background)
class MyTimeTrackApp extends App.AppBase {
    hidden var _session;
    hidden var _persistence;
    hidden var _timerService;
    hidden var _hrService;

    function initialize() {
        System.println("MyTimeTrackApp:init begin");
        try {
            System.println("MyTimeTrackApp:AppBase.initialize");
            App.AppBase.initialize();
        } catch (exInit) {
            System.println("Error during AppBase.initialize: " + exInit.getErrorMessage());
            exInit.printStackTrace();
        }

        _session = null;
        _persistence = null;
        _timerService = null;
        _hrService = null;

        System.println("MyTimeTrackApp:init complete");
    }

    function onStart(state) {
        try {
            //return true;
            App.AppBase.onStart(state);
        } catch (ex) {
            System.println("Error in onStart: " + ex.getErrorMessage());
            //return false;
        }
    }

    function getInitialView() {
        try {
            if (_session == null) {
                _session = new Models.SessionState();
            }
            if (_persistence == null) {
                _persistence = new Services.PersistenceService();
            }
            if (_timerService == null) {
                _timerService = new Services.TimerService({ :sessionState => _session });
            }
            if (_hrService == null) {
                _hrService = new Services.HeartrateService({ :sessionState => _session });
            }

            var activityView = new MyTimeTrackView();
            var summaryView = new IntervalSummaryView();
            
            // Initialize views
            activityView.initialize();
            summaryView.initialize();

            var delegate = new MyTimeTrackDelegate({
                :view => activityView,
                :summaryView => summaryView,
                :session => _session,
                :timerService => _timerService,
                :hrService => _hrService,
                :persistence => _persistence
            });
            
            return [activityView, delegate];
        } catch(ex) {
            ex.printStackTrace();
            // fall back to a simple error view
            var fallback = new MyTimeTrackView(); // or reuse a known-good view
            fallback.initialize();
            return [fallback];
        }
    }
}




