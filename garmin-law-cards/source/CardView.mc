import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

class CardView extends WatchUi.View {
    // Layout, in percent of the screen. These defaults keep every corner of the
    // text box inside a round display; initialize() widens them for rectangles.
    private var _boxWidth as Number = 78;
    private var _boxTop as Number = 21;
    private var _boxHeight as Number = 53;
    private var _dotsX as Number = 95;
    private var _againX as Number = 34;
    private var _knewX as Number = 66;
    private const FOOTER_Y = 83;
    private const CENTER = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;

    var session as Session;
    private var _lines as Array?;
    private var _page as Number = 0;
    private var _pageCount as Number = 1;

    function initialize(cardSession as Session) {
        View.initialize();
        session = cardSession;
        if (System.getDeviceSettings().screenShape == System.SCREEN_SHAPE_RECTANGLE) {
            _boxWidth = 88;
            _boxTop = 18;
            _boxHeight = 58;
            _dotsX = 97;
            _againX = 25;
            _knewX = 75;
        }
    }

    // Call after the session changes, so the new text is laid out from page 1.
    function refresh() as Void {
        _lines = null;
        _page = 0;
        _pageCount = 1;
        WatchUi.requestUpdate();
    }

    function turnPage(step as Number) as Void {
        var next = _page + step;
        if (next >= 0 && next < _pageCount) {
            _page = next;
            WatchUi.requestUpdate();
        }
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.clear();
        if (session.isDone()) {
            drawSummary(dc);
        } else {
            drawCard(dc);
        }
    }

    private function drawCard(dc as Graphics.Dc) as Void {
        var w = dc.getWidth();
        var h = dc.getHeight();
        var font = session.showingAnswer ? Graphics.FONT_XTINY : Graphics.FONT_TINY;
        var lineHeight = dc.getFontHeight(font);
        var boxHeight = h * _boxHeight / 100;
        var perPage = boxHeight / lineHeight;

        var lines = _lines;
        if (lines == null) {
            lines = TextWrap.wrap(dc, session.text(), font, w * _boxWidth / 100);
            _lines = lines;
            _pageCount = (lines.size() + perPage - 1) / perPage;
        }

        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawText(w / 2, h * 12 / 100, Graphics.FONT_XTINY, session.positionLabel(), CENTER);

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        var first = _page * perPage;
        var count = lines.size() - first;
        if (count > perPage) {
            count = perPage;
        }
        var y = h * _boxTop / 100 + (boxHeight - count * lineHeight) / 2;
        for (var i = 0; i < count; i++) {
            dc.drawText(w / 2, y + i * lineHeight, font, lines[first + i] as String,
                Graphics.TEXT_JUSTIFY_CENTER);
        }

        drawPageDots(dc, w, h);
        drawFooter(dc, w, h);
    }

    private function drawPageDots(dc as Graphics.Dc, w as Number, h as Number) as Void {
        if (_pageCount < 2) {
            return;
        }
        var gap = h * 5 / 100;
        var top = h / 2 - gap * (_pageCount - 1) / 2;
        for (var i = 0; i < _pageCount; i++) {
            dc.setColor(i == _page ? Graphics.COLOR_WHITE : Graphics.COLOR_DK_GRAY,
                Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(w * _dotsX / 100, top + i * gap, w / 90 + 1);
        }
    }

    private function drawFooter(dc as Graphics.Dc, w as Number, h as Number) as Void {
        var y = h * FOOTER_Y / 100;
        if (!session.showingAnswer) {
            dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
            dc.drawText(w / 2, y, Graphics.FONT_XTINY,
                WatchUi.loadResource(Rez.Strings.TapToFlip) as String, CENTER);
            return;
        }
        dc.setColor(Graphics.COLOR_DK_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawLine(w / 2, h * 78 / 100, w / 2, h * 90 / 100);
        dc.setColor(Graphics.COLOR_ORANGE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(w * _againX / 100, y, Graphics.FONT_XTINY,
            WatchUi.loadResource(Rez.Strings.Again) as String, CENTER);
        dc.setColor(Graphics.COLOR_GREEN, Graphics.COLOR_TRANSPARENT);
        dc.drawText(w * _knewX / 100, y, Graphics.FONT_XTINY,
            WatchUi.loadResource(Rez.Strings.KnewIt) as String, CENTER);
    }

    private function drawSummary(dc as Graphics.Dc) as Void {
        var x = dc.getWidth() / 2;
        var h = dc.getHeight();
        var missed = session.missed.size();
        dc.drawText(x, h * 28 / 100, Graphics.FONT_SMALL,
            WatchUi.loadResource(Rez.Strings.Done) as String, CENTER);
        dc.setColor(Graphics.COLOR_GREEN, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, h * 45 / 100, Graphics.FONT_TINY,
            (WatchUi.loadResource(Rez.Strings.KnewIt) as String) + ": " + session.knewCount, CENTER);
        dc.setColor(Graphics.COLOR_ORANGE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, h * 57 / 100, Graphics.FONT_TINY,
            (WatchUi.loadResource(Rez.Strings.Again) as String) + ": " + missed, CENTER);
        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, h * 76 / 100, Graphics.FONT_XTINY,
            WatchUi.loadResource(missed > 0 ? Rez.Strings.RetryMissed : Rez.Strings.TapToExit) as String,
            CENTER);
    }
}

// onSelect is deliberately not overridden: it would swallow taps before onTap
// could tell the left half of the screen from the right.
class CardDelegate extends WatchUi.BehaviorDelegate {
    private var _view as CardView;
    private var _menu as DeckMenuDelegate;

    function initialize(view as CardView, menu as DeckMenuDelegate) {
        BehaviorDelegate.initialize();
        _view = view;
        _menu = menu;
    }

    function onTap(event as WatchUi.ClickEvent) as Boolean {
        var half = System.getDeviceSettings().screenWidth / 2;
        advance(event.getCoordinates()[0] >= half);
        return true;
    }

    // The action button flips the card, then counts as "Knew it".
    function onKey(event as WatchUi.KeyEvent) as Boolean {
        if (event.getKey() == WatchUi.KEY_ENTER) {
            advance(true);
            return true;
        }
        return false;
    }

    // Swipe up.
    function onNextPage() as Boolean {
        _view.turnPage(1);
        return true;
    }

    // Swipe down.
    function onPreviousPage() as Boolean {
        _view.turnPage(-1);
        return true;
    }

    function onBack() as Boolean {
        _menu.refresh();
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
        return true;
    }

    private function advance(knewIt as Boolean) as Void {
        var session = _view.session;
        if (session.isDone()) {
            if (session.missed.size() == 0) {
                onBack();
                return;
            }
            session.retryMissed();
        } else if (session.showingAnswer) {
            session.rate(knewIt);
        } else {
            session.flip();
        }
        _view.refresh();
    }
}
