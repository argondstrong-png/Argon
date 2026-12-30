import Toybox.Application;
import Toybox.Background;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.WatchUi;

(:background)
class RandomCallApp extends Application.AppBase {
    // An accepted call is opened within this many seconds. Later than that, the
    // data is left over from a call that was dismissed.
    private const CALL_MAX_AGE = 600;

    private var _calledAt as Number = 0;

    function initialize() {
        AppBase.initialize();
    }

    function getServiceDelegate() as [System.ServiceDelegate] {
        return [new CallService()];
    }

    // Arrives before getInitialView() when the background service left data.
    function onBackgroundData(data as Application.PersistableType) as Void {
        if (data instanceof Number) {
            _calledAt = data;
        }
    }

    // Runs only when the app is opened, never in the background.
    (:typecheck(disableBackgroundCheck))
    function getInitialView() as [WatchUi.Views] or [WatchUi.Views, WatchUi.InputDelegates] {
        Cards.updateDue();
        CallTimer.ensureScheduled();
        if (Time.now().value() - _calledAt < CALL_MAX_AGE) {
            var view = new CardView(null);
            return [view, new CardDelegate(view)];
        }
        return [new HomeView(), new HomeDelegate()];
    }
}

// Runs in the background each time a call is due.
(:background)
class CallService extends System.ServiceDelegate {
    function initialize() {
        ServiceDelegate.initialize();
    }

    function onTemporalEvent() as Void {
        CallTimer.scheduleNext();

        // A call can fire late, for example after the watch was off, so check
        // again that this is not quiet time.
        var subject = Subjects.toCall(Clock.weekday(), Clock.today());
        if (subject != null
                && !Schedule.isQuiet(Clock.minuteOfDay(), Clock.weekday(), Settings.load())
                && !System.getDeviceSettings().doNotDisturb) {
            Background.requestApplicationWake("Random Call: " + Subjects.NAMES[subject] + ". Open now?");
            Background.exit(Time.now().value());
        }
        Background.exit(null);
    }
}

// Registers the single background event that Garmin allows an app.
(:background)
module CallTimer {
    function scheduleNext() as Void {
        Math.srand(System.getTimer() + Time.now().value());
        var minutes = Schedule.minutesUntilNext(
            Clock.minuteOfDay(), Clock.weekday(), Settings.load(), Math.rand());
        if (minutes == null) {
            Background.deleteTemporalEvent();
        } else {
            Background.registerForTemporalEvent(Time.now().add(new Time.Duration(minutes * 60)));
        }
    }

    // Leaves a pending call alone, so opening the app does not postpone it.
    function ensureScheduled() as Void {
        if (Background.getTemporalEventRegisteredTime() == null) {
            scheduleNext();
        }
    }
}

(:background)
module Clock {
    function minuteOfDay() as Number {
        var now = System.getClockTime();
        return now.hour * 60 + now.min;
    }

    // 1 is Sunday, 7 is Saturday.
    function weekday() as Number {
        return Gregorian.info(Time.now(), Time.FORMAT_SHORT).day_of_week as Number;
    }

    // Local calendar day, as a day count.
    function today() as Number {
        return (Time.now().value() + System.getClockTime().timeZoneOffset) / 86400;
    }
}
