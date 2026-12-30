import Toybox.Application;
import Toybox.Lang;
import Toybox.Math;
import Toybox.WatchUi;

// One question together with the subject it belongs to.
class Card {
    var subject as Number;
    var id as String;
    var label as String;
    var facts as String;
    var line as String;
    var trap as String;

    function initialize(subjectIndex as Number, data as Dictionary) {
        subject = subjectIndex;
        id = data["id"] as String;
        label = data["k"] as String;
        facts = data["f"] as String;
        line = data["l"] as String;
        trap = data["t"] as String;
    }
}

// Reads the cards and keeps each card's spaced repetition record in Storage.
module Cards {
    function load(subject as Number) as Array<Dictionary> {
        // Same order as Subjects.IDS.
        var decks = [
            Rez.JsonData.Commercial,
            Rez.JsonData.Succession,
            Rez.JsonData.Evidence,
            Rez.JsonData.Taxation,
            Rez.JsonData.Property,
            Rez.JsonData.AdminLaw
        ] as Array<ResourceId>;
        return WatchUi.loadResource(decks[subject]) as Array<Dictionary>;
    }

    function records(subject as Number) as Dictionary<String, Array<Number> > {
        var saved = Application.Storage.getValue("srs_" + Subjects.IDS[subject]);
        return (saved == null ? {} : saved) as Dictionary<String, Array<Number> >;
    }

    // Records the answer and returns the day the card comes back.
    function answer(card as Card, gotIt as Boolean, today as Number) as Number {
        var all = records(card.subject);
        var record = Srs.answer(all[card.id], gotIt, today);
        all[card.id] = record;
        Application.Storage.setValue("srs_" + Subjects.IDS[card.subject],
            all as Dictionary<Application.Storage.KeyType, Application.Storage.ValueType>);
        updateDue();
        return record[1];
    }

    // Saves the earliest due day of each subject for the background service.
    // Day 0 means there is a card that was never answered.
    function updateDue() as Void {
        for (var s = 0; s < Subjects.IDS.size(); s++) {
            var cards = load(s);
            var all = records(s);
            var earliest = null as Number?;
            for (var i = 0; i < cards.size(); i++) {
                var record = all[cards[i]["id"] as String];
                var due = record == null ? 0 : record[1];
                if (earliest == null || due < earliest) {
                    earliest = due;
                }
            }
            if (earliest == null) {
                Application.Storage.deleteValue("due_" + Subjects.IDS[s]);
            } else {
                Application.Storage.setValue("due_" + Subjects.IDS[s], earliest);
            }
        }
    }

    // The next card to ask: the day's subject first, and within a subject, cards
    // that were missed, then other due cards, then new ones. Null when done.
    function pick(weekday as Number, today as Number) as Card? {
        var subject = Subjects.toCall(weekday, today);
        if (subject == null) {
            return null;
        }
        var cards = load(subject);
        var all = records(subject);
        var groups = [[], [], []] as Array<Array<Dictionary> >;
        for (var i = 0; i < cards.size(); i++) {
            var record = all[cards[i]["id"] as String];
            if (record == null) {
                groups[2].add(cards[i]);
            } else if (record[1] <= today) {
                groups[record[0] == 0 ? 0 : 1].add(cards[i]);
            }
        }
        for (var g = 0; g < groups.size(); g++) {
            if (groups[g].size() > 0) {
                return new Card(subject, groups[g][Math.rand() % groups[g].size()]);
            }
        }
        return null;
    }

    // Cards whose last answer was a miss.
    function weakSpots() as Array<Card> {
        var result = [] as Array<Card>;
        for (var s = 0; s < Subjects.IDS.size(); s++) {
            var cards = load(s);
            var all = records(s);
            for (var i = 0; i < cards.size(); i++) {
                var record = all[cards[i]["id"] as String];
                if (record != null && record[0] == 0) {
                    result.add(new Card(s, cards[i]));
                }
            }
        }
        return result;
    }

    function dueLabel(day as Number, today as Number) as String {
        var days = day - today;
        if (days <= 0) {
            return "today";
        }
        return days == 1 ? "tomorrow" : "in " + days + " days";
    }
}
