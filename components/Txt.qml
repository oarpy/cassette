import QtQuick
import qs.theme

// Text that follows the style's type system.
//
// role: hero | display | headline | title | body | label | caption | mono
// Display roles use the display family; labels honour the style's uppercase
// and tracking rules.
Text {
    id: root

    property string role: "body"
    readonly property bool isDisplay: role === "hero" || role === "display" || role === "headline"

    color: Theme.text
    font.family: role === "mono" ? Theme.fontMono : isDisplay ? Theme.fontDisplay : Theme.fontBody
    font.pixelSize: Theme.fontSize(role === "mono" ? "label" : role)
    font.weight: isDisplay ? Theme.displayWeight : role === "title" ? Math.max(Font.DemiBold, Theme.bodyWeight) : Theme.bodyWeight
    font.letterSpacing: role === "hero" || role === "display" ? Theme.style.displaySpacing : role === "label" || role === "caption" ? Theme.style.labelSpacing : 0
    font.capitalization: (role === "label" || role === "caption") && Theme.style.upperLabels ? Font.AllUppercase : Font.MixedCase
    elide: Text.ElideRight
    verticalAlignment: Text.AlignVCenter
}
