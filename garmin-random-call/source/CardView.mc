import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
import Toybox.WatchUi;

// Walks through one card: facts, first letters, full line, trap, then the mark.
class CardView extends WatchUi.View {
    enum {
        FACTS,
        LETTERS,
        LINE,
        TRAP,
        RESULT
    }

    private const CENTER = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;
    private const PINK = 0xFFB9A8;
    private const ORANGE = 0xFF7A45;
    private const GREEN = 0x4BE08A;
    private const FONT = Graphics.FONT_XTINY;

    // Layout, in percent of the screen. These defaults keep every corner of the
    // text box inside a round display; initialize() widens them for rectangles.
    private var _boxWidth as Number = 78;
    private var _boxTop as Number = 21;
    private var _boxHeight as Number = 53;
    private var _dotsX as Number = 95;
    private var _missedX as Number = 34;
    private var _gotX as Number = 66;

    private var _card as Card?;
    private var _single as Boolean;
    private var _stage as Number = FACTS;
    private var _gotIt as Boolean = false;
    private var _dueDay as Number = 0;
    private var _lines as Array?;
    private var _page as Number = 0;
    private var _pageCount as Number = 1;

    // Shows the given card once, or with null, every card that is ready.
    function initialize(card as Card?) {
        View.initialize();
        Math.srand(System.getTimer());
        _single = card != null;
        _card = card != null ? card : Cards.pick(Clock.weekday(), Clock.today());
        if (System.getDeviceSettings().screenShape == System.SCREEN_SHAPE_RECTANGLE) {
            _boxWidth = 88;
            _boxTop = 18;
            _boxHeight = 58;
            _dotsX = 97;
            _missedX = 25;
            _gotX = 75;
        }
    }

    // A tap or the action button. Returns false when there is nothing left.
    function advance(rightHalf as Boolean) as Boolean {
        var card = _card;
        if (card == null) {
            return false;
        }
        if (_page < _pageCount - 1) {
            turnPage(1);
            return true;
        }
        if (_stage == RESULT) {
            if (_single) {
                return false;
            }
            _card = Cards.pick(Clock.weekday(), Clock.today());
            _stage = FACTS;
        } else if (_stage == TRAP) {
            _gotIt = rightHalf;
            _dueDay = Cards.answer(card, rightHalf, Clock.today());
            _stage = RESULT;
        } else {
            _stage++;
        }
        _lines = null;
        _page = 0;
        _pageCount = 1;
        WatchUi.requestUpdate();
        return true;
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
        var card = _card;
        if (card == null) {
            text(dc, 50, 38, Graphics.FONT_SMALL, GREEN, "All done");
            text(dc, 50, 54, FONT, Graphics.COLOR_WHITE, "Nothing due today");
            text(dc, 50, 83, FONT, Graphics.COLOR_LT_GRAY, "Tap to close");
        } else if (_stage == RESULT) {
            text(dc, 50, 33, Graphics.FONT_MEDIUM, _gotIt ? GREEN : ORANGE, _gotIt ? "Got it" : "Missed");
            text(dc, 50, 52, FONT, Graphics.COLOR_WHITE, card.label);
            text(dc, 50, 62, FONT, Graphics.COLOR_WHITE, "Back " + Cards.dueLabel(_dueDay, Clock.today()));
            text(dc, 50, 83, FONT, Graphics.COLOR_LT_GRAY, _single ? "Tap to go back" : "Tap for next");
        } else {
            drawStage(dc, card);
        }
    }

    private function text(dc as Graphics.Dc, x as Number, y as Number, font as Graphics.FontType,
            color as Number, value as String) as Void {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(dc.getWidth() * x / 100, dc.getHeight() * y / 100, font, value, CENTER);
    }

    private function stageText(card as Card) as String {
        switch (_stage) {
            case FACTS:
                return card.facts;
            case LETTERS:
                return TextWrap.firstLetters(card.line);
            case LINE:
                return card.line;
            default:
                return card.trap;
        }
    }

    private function drawStage(dc as Graphics.Dc, card as Card) as Void {
        var w = dc.getWidth();
        var h = dc.getHeight();
        var lineHeight = dc.getFontHeight(FONT);
        var boxHeight = h * _boxHeight / 100;
        var perPage = boxHeight / lineHeight;

        var lines = _lines;
        if (lines == null) {
            lines = TextWrap.wrap(dc, stageText(card), FONT, w * _boxWidth / 100);
            _lines = lines;
            _pageCount = (lines.size() + perPage - 1) / perPage;
        }

        // The article stays hidden until the facts have been answered.
        var title = _stage == FACTS ? Subjects.NAMES[card.subject]
            : (_stage == TRAP ? "Scope trap" : card.label);
        text(dc, 50, 12, FONT, _stage == TRAP ? ORANGE : PINK, title);

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        var first = _page * perPage;
        var count = lines.size() - first;
        if (count > perPage) {
            count = perPage;
        }
        var y = h * _boxTop / 100 + (boxHeight - count * lineHeight) / 2;
        for (var i = 0; i < count; i++) {
            dc.drawText(w / 2, y + i * lineHeight, FONT, lines[first + i] as String,
                Graphics.TEXT_JUSTIFY_CENTER);
        }

        drawPageDots(dc, w, h);
        if (_page < _pageCount - 1) {
            text(dc, 50, 83, FONT, Graphics.COLOR_LT_GRAY, "More");
        } else if (_stage == TRAP) {
            dc.setColor(Graphics.COLOR_DK_GRAY, Graphics.COLOR_TRANSPARENT);
            dc.drawLine(w / 2, h * 78 / 100, w / 2, h * 90 / 100);
            text(dc, _missedX, 83, FONT, ORANGE, "Missed");
            text(dc, _gotX, 83, FONT, GREEN, "Got it");
        } else {
            var hints = ["Say it, then tap", "Show full line", "Show the trap"] as Array<String>;
            text(dc, 50, 83, FONT, Graphics.COLOR_LT_GRAY, hints[_stage]);
        }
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
}

// onSelect is deliberately not overridden: it would swallow taps before onTap
// could tell the left half of the screen from the right.
class CardDelegate extends WatchUi.BehaviorDelegate {
    private var _view as CardView;

    function initialize(view as CardView) {
        BehaviorDelegate.initialize();
        _view = view;
    }

    function onTap(event as WatchUi.ClickEvent) as Boolean {
        advance(event.getCoordinates()[0] >= System.getDeviceSettings().screenWidth / 2);
        return true;
    }

    // The action button works like a tap, and marks "Got it" at the end.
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

    // Leaving: back to the menu, or out of the app when a call opened it.
    private function advance(rightHalf as Boolean) as Void {
        if (!_view.advance(rightHalf)) {
            WatchUi.popView(WatchUi.SLIDE_RIGHT);
        }
    }
}
