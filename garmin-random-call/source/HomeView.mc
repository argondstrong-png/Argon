import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

class HomeView extends WatchUi.View {
    function initialize() {
        View.initialize();
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        var center = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;
        var x = dc.getWidth() / 2;
        var h = dc.getHeight();
        var subject = Subjects.toCall(Clock.weekday(), Clock.today());

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.clear();
        dc.drawText(x, h * 38 / 100, Graphics.FONT_MEDIUM, "Random Call", center);
        dc.setColor(0xFFB9A8, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, h * 54 / 100, Graphics.FONT_XTINY,
            subject == null ? "Nothing due today" : Subjects.NAMES[subject], center);
        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, h * 76 / 100, Graphics.FONT_XTINY, "Tap to start", center);
    }
}

class HomeDelegate extends WatchUi.BehaviorDelegate {
    function initialize() {
        BehaviorDelegate.initialize();
    }

    // Fires for both a tap and the action button.
    function onSelect() as Boolean {
        var menu = new WatchUi.Menu2({:title => "Random Call"});
        menu.addItem(new WatchUi.MenuItem("Call me now", null, :call, null));
        menu.addItem(new WatchUi.MenuItem("Weak spots", null, :weak, null));
        menu.addItem(new WatchUi.MenuItem("Settings", null, :settings, null));
        WatchUi.pushView(menu, new HomeMenuDelegate(), WatchUi.SLIDE_LEFT);
        return true;
    }
}

class HomeMenuDelegate extends WatchUi.Menu2InputDelegate {
    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var id = item.getId();
        if (id == :call) {
            var view = new CardView(null);
            WatchUi.pushView(view, new CardDelegate(view), WatchUi.SLIDE_LEFT);
        } else if (id == :weak) {
            WeakSpots.open();
        } else {
            SettingsMenu.open();
        }
    }
}

module WeakSpots {
    function open() as Void {
        var cards = Cards.weakSpots();
        var menu = new WatchUi.Menu2({:title => "Weak spots"});
        for (var i = 0; i < cards.size(); i++) {
            var record = Cards.records(cards[i].subject)[cards[i].id] as Array<Number>;
            menu.addItem(new WatchUi.MenuItem(cards[i].label,
                "Due " + Cards.dueLabel(record[1], Clock.today()), i, null));
        }
        if (cards.size() == 0) {
            menu.addItem(new WatchUi.MenuItem("None yet", "Misses show up here", null, null));
        }
        WatchUi.pushView(menu, new WeakSpotsDelegate(cards), WatchUi.SLIDE_LEFT);
    }
}

class WeakSpotsDelegate extends WatchUi.Menu2InputDelegate {
    private var _cards as Array<Card>;

    function initialize(cards as Array<Card>) {
        Menu2InputDelegate.initialize();
        _cards = cards;
    }

    // The list is replaced by the card, so it is never shown out of date.
    function onSelect(item as WatchUi.MenuItem) as Void {
        var index = item.getId();
        if (index instanceof Number) {
            var view = new CardView(_cards[index]);
            WatchUi.switchToView(view, new CardDelegate(view), WatchUi.SLIDE_LEFT);
        }
    }
}
