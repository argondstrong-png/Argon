import Toybox.Lang;

// Spaced repetition. A card's record is [step, day it is due]. A card that was
// never answered has no record. Step 0 means the last answer was a miss.
module Srs {
    const INTERVALS = [1, 3, 7, 14, 30] as Array<Number>;

    function answer(record as Array<Number>?, gotIt as Boolean, today as Number) as Array<Number> {
        if (!gotIt) {
            return [0, today + INTERVALS[0]] as Array<Number>;
        }
        if (record == null) {
            return [1, today + INTERVALS[1]] as Array<Number>;
        }
        if (record[1] > today) {
            // Practising early does not count as remembering over time.
            return record;
        }
        var step = record[0] + 1;
        if (step >= INTERVALS.size()) {
            step = INTERVALS.size() - 1;
        }
        return [step, today + INTERVALS[step]] as Array<Number>;
    }
}
