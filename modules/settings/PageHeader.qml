import QtQuick
import qs.theme
import qs.components

Column {
    property string title: ""
    property string sub: ""

    spacing: 6
    bottomPadding: 10

    TypeText { role: "display"; font.pixelSize: Math.round(44 * Math.max(0.7, Theme.style.displayScale)); fullText: parent.title; cursor: false }
    Txt { width: parent.width; role: "body"; color: Theme.textMuted; wrapMode: Text.Wrap; text: parent.sub }
}
