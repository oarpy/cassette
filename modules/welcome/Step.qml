import QtQuick
import qs.theme
import qs.components
import qs.services

// Base for every page of the welcome wizard.
//
// Pages slide sideways as a strip: `pos` is the distance to the current step
// and animates with the style's own curve, so the strip springs (Expressive),
// snaps to the grid (Píxel) or cuts almost instantly (Terminal).
// Inside a page, elements cascade in from one driver: bind them to `at(i)`,
// which returns that element's 0→1 entrance, delayed by its order.
Item {
    id: root

    required property int index
    property string eyebrow: ""
    property string title: ""
    property string sub: ""
    default property alias body: content.data
    readonly property bool active: Panels.welcomeStep === index && Panels.welcome
    readonly property alias bodyHeight: content.height

    property real pos: index - Panels.welcomeStep
    Behavior on pos {
        NumberAnimation { duration: Theme.slow; easing.type: Theme.easing; easing.overshoot: Theme.overshoot * 0.6 }
    }

    // Entrance driver for the cascade; replayed every time the page becomes current.
    property real enter: 0
    onActiveChanged: {
        if (!active)
            return;
        enter = 0;
        entrance.restart();
    }
    Component.onCompleted: if (active) entrance.restart()

    NumberAnimation {
        id: entrance

        target: root
        property: "enter"
        from: 0
        to: 1
        duration: Theme.slow * 1.8
    }

    function at(order) {
        const stagger = 0.11;
        let v = Math.max(0, Math.min(1, root.enter * (1 + stagger * 10) - stagger * order));
        v = 1 - Math.pow(1 - v, 3);
        // Píxel moves in frames: quantize so elements pop in steps.
        return Theme.snap > 0 ? Math.round(v * 4) / 4 : v;
    }

    x: Theme.px(pos * 84)
    opacity: Math.max(0, 1 - Math.abs(pos) * 1.6)
    visible: opacity > 0.01
    clip: false

    Column {
        id: header

        width: parent.width
        spacing: 8

        Txt {
            role: "label"
            color: Theme.accentText
            text: root.eyebrow
            opacity: root.at(0)
            transform: Translate { y: Theme.px(10 * (1 - root.at(0))) }
        }

        TypeText {
            width: parent.width
            role: "display"
            font.pixelSize: Math.round(46 * Math.max(0.68, Theme.style.displayScale))
            wrapMode: Text.Wrap
            elide: Text.ElideNone
            fullText: root.title
            run: root.active
            cursor: false
            opacity: root.at(1)
            transform: Translate { y: Theme.px(14 * (1 - root.at(1))) }
        }

        Txt {
            visible: root.sub !== ""
            width: Math.min(parent.width, 760)
            role: "body"
            color: Theme.textMuted
            wrapMode: Text.Wrap
            elide: Text.ElideNone
            text: root.sub
            opacity: root.at(2)
            transform: Translate { y: Theme.px(14 * (1 - root.at(2))) }
        }
    }

    Item {
        id: content

        anchors.top: header.bottom
        anchors.topMargin: 26
        anchors.bottom: parent.bottom
        width: parent.width
    }
}
