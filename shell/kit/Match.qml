import QtQuick
import qs

// A result's name, with the letters you typed in bold. Never in colour.
Label {
    id: root

    property string plain
    property string query

    function escaped(s: string): string {
        return s.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;");
    }

    textFormat: Text.StyledText
    text: {
        const at = query === "" ? -1 : plain.toLowerCase().indexOf(query.toLowerCase());
        if (at < 0)
            return escaped(plain);
        const end = at + query.length;
        return `${escaped(plain.slice(0, at))}<font color="${root.look.textPrimary}"><b>${escaped(plain.slice(at, end))}</b></font>${escaped(plain.slice(end))}`;
    }
}
