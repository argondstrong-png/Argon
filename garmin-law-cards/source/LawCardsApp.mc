import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

class LawCardsApp extends Application.AppBase {
    function initialize() {
        AppBase.initialize();
    }

    function getInitialView() {
        return [new HomeView(), new HomeDelegate()];
    }
}
