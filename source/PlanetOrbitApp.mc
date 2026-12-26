using Toybox.Application;
using Toybox.WatchUi;

// Entry point following the structure of designbycarlo/mc-garmin-fr55-clock
// with live settings refresh support.
class PlanetOrbitApp extends Application.AppBase {

    var _view = null;

    function initialize() {
        AppBase.initialize();
    }

    function onStart(state) {
    }

    function onStop(state) {
    }

    function getInitialView() {
        _view = new PlanetOrbitView();
        return [_view];
    }

    function onSettingsChanged() {
        if (_view != null) {
            _view.reloadSettings();
        }
        WatchUi.requestUpdate();
    }
}

function getApp() {
    return Application.getApp();
}
