import Toybox.Application;
import Toybox.Lang;

// The school year's subjects, their class days and their terms. Subjects are
// referred to by their position in these lists. To add one, also add its cards
// in Cards.mc and decks.xml.
(:background)
module Subjects {
    const IDS = ["commercial", "succession", "evidence", "taxation", "property", "adminlaw"]
        as Array<String>;
    const NAMES = ["Commercial", "Succession", "Evidence", "Taxation", "Property", "Admin Law"]
        as Array<String>;
    // 1 is Sunday, 7 is Saturday.
    const DAYS = [[2, 4, 6], [3, 5], [4, 6, 7], [3, 5], [2, 4, 6], [3, 5]]
        as Array<Array<Number> >;
    const TERMS = [0, 0, 1, 1, 2, 2] as Array<Number>;
    // The day each term's calls begin, as days since January 1, 1970: any time
    // for the first, then February 28 and April 10, 2027. Each is the day after
    // the previous term ends, which leaves time to read ahead.
    const TERM_OPENS = [0, 20877, 20918] as Array<Number>;

    function term(today as Number) as Number {
        var current = 0;
        for (var i = 0; i < TERM_OPENS.size(); i++) {
            if (today >= TERM_OPENS[i]) {
                current = i;
            }
        }
        return current;
    }

    // The subject with class that day, then the rest of the term's subjects,
    // then finished subjects. On days with no class, the term's subjects take
    // turns going first. Subjects of later terms are left out.
    function order(weekday as Number, today as Number) as Array<Number> {
        var current = term(today);
        var inClass = [] as Array<Number>;
        var others = [] as Array<Number>;
        var finished = [] as Array<Number>;
        for (var i = 0; i < IDS.size(); i++) {
            if (TERMS[i] < current) {
                finished.add(i);
            } else if (TERMS[i] == current) {
                if (DAYS[i].indexOf(weekday) != -1) {
                    inClass.add(i);
                } else {
                    others.add(i);
                }
            }
        }
        if (inClass.size() == 0 && today % 2 == 1) {
            others = others.reverse() as Array<Number>;
        }
        inClass.addAll(others);
        inClass.addAll(finished);
        return inClass;
    }

    // The first subject that has a card ready, or null. Uses the due days saved
    // by Cards.updateDue(), because the background cannot load the cards.
    function toCall(weekday as Number, today as Number) as Number? {
        var subjects = order(weekday, today);
        for (var i = 0; i < subjects.size(); i++) {
            var due = Application.Storage.getValue("due_" + IDS[subjects[i]]);
            if (due instanceof Number && due <= today) {
                return subjects[i];
            }
        }
        return null;
    }
}
