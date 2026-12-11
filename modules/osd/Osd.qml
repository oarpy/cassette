import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.theme
import qs.components
import qs.services

// Volume / brightness on-screen display. Pops in, follows the value with the
// style's slider, hides itself after 1.6 s of inactivity.
Scope {
    id: scope

    property string kind: "volume"
    property bool shown: false

    function show(k) {
        kind = k;
        shown = true;
        hide.restart();
    }

    Connections {
        target: Audio
        function onChanged() { scope.show("volume"); }
    }
    Connections {
        target: Brightness
        function onChanged() { scope.show("brightness"); }
    }

    Timer {
        id: hide
        interval: 1600
        onTriggered: scope.shown = false
    }

    PanelWindow {
        screen: Quickshell.screens[0]
        visible: reveal.active
        color: "transparent"
        anchors.bottom: true
        margins.bottom: Theme.barPosition === "bottom" ? Theme.barSize + 40 : Theme.dockVisible ? 140 : 60
        implicitWidth: 380
        implicitHeight: 92
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "cassette-osd"
        mask: Region {}

        Reveal {
            id: reveal

            anchors.fill: parent
            anchors.margins: 12
            shown: scope.shown
            edge: "bottom"
            mode: Theme.enter === "type" ? "type" : Theme.enter === "drop" ? "drop" : "pop"

            Surface {
                anchors.fill: parent

                Row {
                    anchors.fill: parent
                    anchors.margins: 14
                    spacing: 14

                    Icon {
                        anchors.verticalCenter: parent.verticalCenter
                        name: scope.kind === "volume" ? (Audio.muted ? "volumeMute" : "volume") : "sun"
                        size: 24
                    }

                    Slider {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - 24 - 56 - 28
                        value: scope.kind === "volume" ? (Audio.muted ? 0 : Audio.volume) : Brightness.value
                    }

                    Txt {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 56
                        horizontalAlignment: Text.AlignRight
                        role: "title"
                        font.family: Theme.fontDisplay
                        text: Math.round((scope.kind === "volume" ? Audio.volume : Brightness.value) * 100)
                    }
                }
            }
        }
    }
}
