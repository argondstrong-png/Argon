import Toybox.Lang;
import Toybox.WatchUi;

// The settings list. Each item opens a list of choices.
module SettingsMenu {
    // Same order as the positions in Settings.
    const LABELS = ["Calls a day", "Day starts", "Day ends", "Class starts", "Class ends", "Rest day"]
        as Array<String>;

    function open() as Void {
        var menu = new WatchUi.Menu2({:title => "Settings"});
        var values = Settings.load();
        for (var i = 0; i < LABELS.size(); i++) {
            menu.addItem(new WatchUi.MenuItem(LABELS[i], describe(i, values[i]), i, null));
        }
        WatchUi.pushView(menu, new SettingsDelegate(), WatchUi.SLIDE_LEFT);
    }

    function choices(index as Number) as Array<Number> {
        switch (index) {
            case Settings.CALLS:
                return [0, 3, 5, 8, 10] as Array<Number>;
            case Settings.DAY_START:
                return times(5 * 60, 12 * 60);
            case Settings.DAY_END:
                return times(17 * 60, 23 * 60 + 30);
            case Settings.CLASS_START:
                return times(7 * 60, 20 * 60 + 30);
            case Settings.CLASS_END:
                return times(8 * 60, 22 * 60);
            default:
                return [7, 1, 0] as Array<Number>;
        }
    }

    function times(from as Number, to as Number) as Array<Number> {
        var result = [] as Array<Number>;
        for (var t = from; t <= to; t += 30) {
            result.add(t);
        }
        return result;
    }

    function describe(index as Number, value as Number) as String {
        if (index == Settings.CALLS) {
            return value == 0 ? "Off" : value.toString();
        }
        if (index == Settings.REST_DAY) {
            return value == 0 ? "None" : (value == 1 ? "Sunday" : "Saturday");
        }
        var hour = value / 60;
        return ((hour + 11) % 12 + 1) + ":" + (value % 60).format("%02d") + (hour < 12 ? " AM" : " PM");
    }
}

class SettingsDelegate extends WatchUi.Menu2InputDelegate {
    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var index = item.getId() as Number;
        var options = SettingsMenu.choices(index);
        var current = Settings.load()[index];
        var menu = new WatchUi.Menu2({:title => SettingsMenu.LABELS[index]});
        for (var i = 0; i < options.size(); i++) {
            menu.addItem(new WatchUi.MenuItem(SettingsMenu.describe(index, options[i]), null,
                options[i], null));
        }
        var focus = options.indexOf(current);
        menu.setFocus(focus == -1 ? 0 : focus);
        WatchUi.pushView(menu, new ChoiceDelegate(index, item), WatchUi.SLIDE_LEFT);
    }
}

class ChoiceDelegate extends WatchUi.Menu2InputDelegate {
    private var _index as Number;
    private var _parent as WatchUi.MenuItem;

    function initialize(index as Number, parent as WatchUi.MenuItem) {
        Menu2InputDelegate.initialize();
        _index = index;
        _parent = parent;
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var value = item.getId() as Number;
        Settings.save(_index, value);
        CallTimer.scheduleNext();
        _parent.setSubLabel(SettingsMenu.describe(_index, value));
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}
