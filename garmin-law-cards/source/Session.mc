import Toybox.Lang;
import Toybox.Math;
import Toybox.System;

// One pass through a deck. Holds no drawing code.
class Session {
    var showingAnswer as Boolean = false;
    var knewCount as Number = 0;
    var missed as Array = [];

    private var _deck as Deck;
    private var _queue as Array = [];
    private var _pos as Number = 0;

    function initialize(deck as Deck) {
        _deck = deck;
        Math.srand(System.getTimer());

        var cards = deck.loadCards();
        var ids = deck.knownIds();
        var due = [];
        for (var i = 0; i < cards.size(); i++) {
            if (ids.indexOf(cards[i]["id"]) == -1) {
                due.add(cards[i]);
            }
        }
        // Once every card is known, go through the whole deck as a refresher.
        start(due.size() > 0 ? due : cards);
    }

    function start(cards as Array) as Void {
        _queue = cards;
        for (var i = _queue.size() - 1; i > 0; i--) {
            var j = Math.rand() % (i + 1);
            var swap = _queue[i];
            _queue[i] = _queue[j];
            _queue[j] = swap;
        }
        _pos = 0;
        knewCount = 0;
        missed = [];
        showingAnswer = false;
    }

    function isDone() as Boolean {
        return _pos >= _queue.size();
    }

    function text() as String {
        return _queue[_pos][showingAnswer ? "a" : "q"] as String;
    }

    function positionLabel() as String {
        return (_pos + 1) + "/" + _queue.size();
    }

    function flip() as Void {
        showingAnswer = true;
    }

    function rate(knewIt as Boolean) as Void {
        var card = _queue[_pos];
        _deck.setKnown(card["id"] as String, knewIt);
        if (knewIt) {
            knewCount++;
        } else {
            missed.add(card);
        }
        _pos++;
        showingAnswer = false;
    }

    function retryMissed() as Void {
        start(missed);
    }
}
