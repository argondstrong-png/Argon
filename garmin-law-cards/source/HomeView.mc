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

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.clear();
        dc.drawText(x, h * 42 / 100, Graphics.FONT_MEDIUM,
            WatchUi.loadResource(Rez.Strings.AppName) as String, center);
        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, h * 60 / 100, Graphics.FONT_TINY,
            WatchUi.loadResource(Rez.Strings.TapToStart) as String, center);
    }
}

class HomeDelegate extends WatchUi.BehaviorDelegate {
    function initialize() {
        BehaviorDelegate.initialize();
    }

    // Fires for both a tap and the action button.
    function onSelect() as Boolean {
        var decks = Decks.all();
        var menu = new WatchUi.Menu2({:title => Rez.Strings.AppName});
        for (var i = 0; i < decks.size(); i++) {
            menu.addItem(new WatchUi.MenuItem(decks[i].name, decks[i].progressLabel(), i, null));
        }
        menu.addItem(new WatchUi.MenuItem(Rez.Strings.Reset, null, :reset, null));
        WatchUi.pushView(menu, new DeckMenuDelegate(menu, decks), WatchUi.SLIDE_LEFT);
        return true;
    }
}

class DeckMenuDelegate extends WatchUi.Menu2InputDelegate {
    private var _menu as WatchUi.Menu2;
    private var _decks as Array<Deck>;

    function initialize(menu as WatchUi.Menu2, decks as Array<Deck>) {
        Menu2InputDelegate.initialize();
        _menu = menu;
        _decks = decks;
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var id = item.getId();
        if (id == :reset) {
            var message = WatchUi.loadResource(Rez.Strings.ResetConfirm) as String;
            WatchUi.pushView(new WatchUi.Confirmation(message),
                new ResetDelegate(self), WatchUi.SLIDE_IMMEDIATE);
            return;
        }
        var view = new CardView(new Session(_decks[id as Number]));
        WatchUi.pushView(view, new CardDelegate(view, self), WatchUi.SLIDE_LEFT);
    }

    function resetAll() as Void {
        for (var i = 0; i < _decks.size(); i++) {
            _decks[i].reset();
        }
        refresh();
    }

    // Updates the "3/10 known" line under each deck.
    function refresh() as Void {
        for (var i = 0; i < _decks.size(); i++) {
            var item = _menu.getItem(i);
            if (item != null) {
                item.setSubLabel(_decks[i].progressLabel());
            }
        }
    }
}

class ResetDelegate extends WatchUi.ConfirmationDelegate {
    private var _owner as DeckMenuDelegate;

    function initialize(owner as DeckMenuDelegate) {
        ConfirmationDelegate.initialize();
        _owner = owner;
    }

    function onResponse(response) as Boolean {
        if (response == WatchUi.CONFIRM_YES) {
            _owner.resetAll();
        }
        return true;
    }
}
