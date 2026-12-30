import Toybox.Lang;

// Decides when the next call happens. Pure logic: no clock, storage or drawing.
//
// The day's allowed minutes are split into equal slots, one per call, and each
// call lands at a random minute of its slot. That keeps calls spread out but
// unpredictable. "Active" minutes count from the start of the day and skip class.
(:background)
module Schedule {
    const MIN_GAP = 6; // Garmin refuses background events under 5 minutes apart.

    function max(a as Number, b as Number) as Number {
        return a > b ? a : b;
    }

    function min(a as Number, b as Number) as Number {
        return a < b ? a : b;
    }

    // Weekday class hours come from the settings. Saturday hours are fixed, for
    // the second term's Evidence class, and matter only if Saturday is not the
    // rest day.
    const SATURDAY_START = 13 * 60 + 30;
    const SATURDAY_END = 16 * 60 + 30;

    function classFrom(weekday as Number, s as Array<Number>) as Number {
        var start = weekday == 7 ? SATURDAY_START : s[Settings.CLASS_START];
        return min(max(start, s[Settings.DAY_START]), s[Settings.DAY_END]);
    }

    // Class minutes that fall inside the day.
    function classLength(weekday as Number, s as Array<Number>) as Number {
        if (weekday == 1) {
            return 0;
        }
        var end = weekday == 7 ? SATURDAY_END : s[Settings.CLASS_END];
        return max(0, min(end, s[Settings.DAY_END]) - classFrom(weekday, s));
    }

    function activeLength(weekday as Number, s as Array<Number>) as Number {
        if (weekday == s[Settings.REST_DAY]) {
            return 0;
        }
        return max(0, s[Settings.DAY_END] - s[Settings.DAY_START] - classLength(weekday, s));
    }

    function isQuiet(minute as Number, weekday as Number, s as Array<Number>) as Boolean {
        if (s[Settings.CALLS] == 0 || weekday == s[Settings.REST_DAY]
                || minute < s[Settings.DAY_START] || minute >= s[Settings.DAY_END]) {
            return true;
        }
        var from = classFrom(weekday, s);
        return minute >= from && minute < from + classLength(weekday, s);
    }

    function toClock(active as Number, weekday as Number, s as Array<Number>) as Number {
        var minute = s[Settings.DAY_START] + active;
        return minute >= classFrom(weekday, s) ? minute + classLength(weekday, s) : minute;
    }

    function toActive(minute as Number, weekday as Number, s as Array<Number>) as Number {
        var from = classFrom(weekday, s);
        var length = classLength(weekday, s);
        if (minute >= from + length) {
            minute -= length;
        } else if (minute > from) {
            minute = from;
        }
        return minute - s[Settings.DAY_START];
    }

    // Minutes from now to the next call, or null when calls are off. random is
    // any number from 0 up.
    function minutesUntilNext(minute as Number, weekday as Number, s as Array<Number>,
            random as Number) as Number? {
        var calls = s[Settings.CALLS];
        if (calls == 0) {
            return null;
        }
        for (var day = 0; day <= 7; day++) {
            var on = (weekday - 1 + day) % 7 + 1;
            var length = activeLength(on, s);
            if (length == 0) {
                continue;
            }
            var slot = 0;
            var earliest = 0;
            if (day == 0) {
                var now = toActive(minute, on, s);
                earliest = now + MIN_GAP;
                if (now >= 0) {
                    slot = now * calls / length + 1;
                }
            }
            for (; slot < calls; slot++) {
                var from = max(slot * length / calls, earliest);
                var to = (slot + 1) * length / calls;
                if (from < to) {
                    return day * 1440 + toClock(from + random % (to - from), on, s) - minute;
                }
            }
        }
        return null;
    }
}
