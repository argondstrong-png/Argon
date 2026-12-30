import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

// One subject. Cards live in resources/decks/<id>.json as
// [{"id": ..., "q": ..., "a": ...}]. The ids of known cards are kept in Storage.
class Deck {
    var id as String;
    var name as String;
    private var _resource as ResourceId;

    function initialize(deckId as String, nameResource as ResourceId, cardsResource as ResourceId) {
        id = deckId;
        name = WatchUi.loadResource(nameResource) as String;
        _resource = cardsResource;
    }

    function loadCards() as Array {
        return WatchUi.loadResource(_resource) as Array;
    }

    function knownIds() as Array {
        var saved = Application.Storage.getValue("known_" + id);
        return saved == null ? [] : saved as Array;
    }

    function setKnown(cardId as String, known as Boolean) as Void {
        var ids = knownIds();
        // Always drop the old entry first so an id is never stored twice.
        ids.removeAll(cardId);
        if (known) {
            ids.add(cardId);
        }
        Application.Storage.setValue("known_" + id, ids as Array<Application.Storage.ValueType>);
    }

    function reset() as Void {
        Application.Storage.deleteValue("known_" + id);
    }

    // "3/10 known". Counts only cards still in the deck, in case it was edited.
    function progressLabel() as String {
        var cards = loadCards();
        var ids = knownIds();
        var known = 0;
        for (var i = 0; i < cards.size(); i++) {
            if (ids.indexOf(cards[i]["id"]) != -1) {
                known++;
            }
        }
        return known + "/" + cards.size() + " " + (WatchUi.loadResource(Rez.Strings.Known) as String);
    }
}

module Decks {
    // To add a subject: add its JSON file, register it in decks.xml and
    // strings.xml, then add a line here.
    function all() as Array<Deck> {
        return [
            new Deck("oblicon", Rez.Strings.DeckOblicon, Rez.JsonData.Oblicon),
            new Deck("perfam", Rez.Strings.DeckPerfam, Rez.JsonData.Perfam),
            new Deck("corpo", Rez.Strings.DeckCorpo, Rez.JsonData.Corpo),
            new Deck("consti", Rez.Strings.DeckConsti, Rez.JsonData.Consti),
            new Deck("crim", Rez.Strings.DeckCrim, Rez.JsonData.Crim)
        ] as Array<Deck>;
    }
}
