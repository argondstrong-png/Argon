import Toybox.Application;
import Toybox.Lang;

(:background)
module Settings {
    // Positions in the saved list. Times are minutes after midnight.
    enum {
        CALLS,
        DAY_START,
        DAY_END,
        CLASS_START,
        CLASS_END,
        REST_DAY // 1 is Sunday, 7 is Saturday, 0 is none.
    }

    const DEFAULTS = [5, 7 * 60, 22 * 60, 17 * 60 + 30, 20 * 60 + 30, 7] as Array<Number>;

    function load() as Array<Number> {
        var saved = Application.Storage.getValue("settings");
        return saved instanceof Array ? saved as Array<Number> : DEFAULTS;
    }

    function save(index as Number, value as Number) as Void {
        var values = load().slice(0, null) as Array<Number>;
        values[index] = value;
        Application.Storage.setValue("settings", values as Array<Application.Storage.ValueType>);
    }
}
