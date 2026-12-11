import QtQuick
import qs.theme

// A rolling character: when `value` changes the old glyph slides out and the
// new one rolls in. Píxel steps through it, Terminal swaps instantly.
Item {
    id: root

    property string value: "0"
    property string family: Theme.fontDisplay
    property int pixelSize: 64
    property int weight: Theme.displayWeight
    property color color: Theme.text
    property real letterSpacing: 0

    property string previous: value
    property real roll: 1

    implicitWidth: Math.max(now.implicitWidth, old.implicitWidth)
    implicitHeight: now.implicitHeight
    clip: true

    onValueChanged: {
        if (Theme.style.key === "terminal" || Theme.speed === 0) {
            previous = value;
            return;
        }
        rollAnim.restart();
    }

    NumberAnimation {
        id: rollAnim

        target: root
        property: "roll"
        from: 0
        to: 1
        duration: Theme.slow
        easing.type: Theme.style.key === "pixel" ? Easing.Linear : Easing.OutBack
        easing.overshoot: Theme.overshoot
        onFinished: root.previous = root.value
    }

    readonly property real r: Theme.style.key === "pixel" ? Math.round(roll * 4) / 4 : roll

    Text {
        id: old

        text: root.previous
        visible: root.r < 1
        y: -root.height * root.r
        opacity: 1 - root.r
        font.family: root.family
        font.pixelSize: root.pixelSize
        font.weight: root.weight
        font.letterSpacing: root.letterSpacing
        color: root.color
    }

    Text {
        id: now

        text: root.value
        y: root.height * (1 - root.r)
        font.family: root.family
        font.pixelSize: root.pixelSize
        font.weight: root.weight
        font.letterSpacing: root.letterSpacing
        color: root.color
    }
}
