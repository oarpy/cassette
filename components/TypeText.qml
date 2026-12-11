import QtQuick
import qs.theme

// Text that types itself in when `run` turns true (Terminal) and shows a
// blinking block cursor. Other styles render it as plain text.
Txt {
    id: root

    property string fullText: ""
    property bool run: true
    property bool cursor: Theme.style.key === "terminal"
    property int chars: fullText.length
    readonly property bool typing: Theme.style.key === "terminal" && Theme.speed > 0

    text: fullText.slice(0, chars) + (cursor && blink.on ? "▌" : cursor ? " " : "")

    onRunChanged: restart()
    onFullTextChanged: restart()

    function restart() {
        if (!typing || !run) {
            chars = fullText.length;
            return;
        }
        typer.stop();
        chars = 0;
        typer.start();
    }

    NumberAnimation {
        id: typer

        target: root
        property: "chars"
        from: 0
        to: root.fullText.length
        duration: root.fullText.length * 28
    }

    Timer {
        id: blink

        property bool on: true
        interval: 530
        repeat: true
        running: root.cursor && root.visible
        onTriggered: on = !on
    }
}
