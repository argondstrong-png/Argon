import Toybox.Graphics;
import Toybox.Lang;

module TextWrap {
    // Splits text into lines no wider than maxWidth pixels.
    function wrap(dc as Graphics.Dc, text as String, font as Graphics.FontType, maxWidth as Number) as Array {
        var lines = [];
        var line = "";
        var rest = text;
        while (rest.length() > 0) {
            var space = rest.find(" ");
            var word = space == null ? rest : rest.substring(0, space) as String;
            rest = space == null ? "" : rest.substring(space + 1, rest.length()) as String;

            var candidate = line.length() == 0 ? word : line + " " + word;
            if (line.length() > 0 && dc.getTextWidthInPixels(candidate, font) > maxWidth) {
                lines.add(line);
                line = word;
            } else {
                line = candidate;
            }
        }
        if (line.length() > 0) {
            lines.add(line);
        }
        return lines;
    }
}
