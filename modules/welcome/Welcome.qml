import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.config
import qs.theme
import qs.components
import qs.services

// First-run wizard: style → colours → layout → shortcuts.
//
// Opens by itself while Config.welcomeDone is false, and again on demand
// (`ipc call cassette welcome`, Settings → Acerca de). Every choice applies
// live, so the backdrop is only dimmed: the user watches the shell restyle
// itself behind the card.
// Keyboard: → / Enter next · ← back · Esc skip.
Scope {
    PanelWindow {
        id: win

        readonly property int step: Panels.welcomeStep
        readonly property int last: Panels.welcomeSteps - 1

        function next() {
            if (step >= last)
                Panels.finishWelcome();
            else
                Panels.welcomeStep = step + 1;
        }
        function back() {
            Panels.welcomeStep = Math.max(0, step - 1);
        }

        screen: Quickshell.screens[0]
        visible: reveal.active
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        anchors { top: true; bottom: true; left: true; right: true }
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "cassette-welcome"
        WlrLayershell.keyboardFocus: Panels.welcome ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

        Rectangle {
            anchors.fill: parent
            color: Theme.alpha("#000000", (Theme.dark ? 0.42 : 0.22) * reveal.progress)

            // Swallow clicks: the wizard is modal, the backdrop does not close it.
            MouseArea { anchors.fill: parent }
        }

        Reveal {
            id: reveal

            shown: Panels.welcome
            edge: "center"
            width: Math.min(1060, parent.width - 80)
            height: Math.min(700, parent.height - 80)
            anchors.centerIn: parent
            onShownChanged: if (shown) keys.forceActiveFocus()

            Item {
                id: keys

                anchors.fill: parent
                focus: true
                Keys.onPressed: event => {
                    if (event.key === Qt.Key_Right || event.key === Qt.Key_Return || event.key === Qt.Key_Enter)
                        win.next();
                    else if (event.key === Qt.Key_Left)
                        win.back();
                    else if (event.key === Qt.Key_Escape)
                        Panels.finishWelcome();
                    else
                        return;
                    event.accepted = true;
                }
            }

            Surface {
                id: card

                anchors.fill: parent
                level: "panel"

                // ----- top: brand + step counter + skip --------------------------------
                Item {
                    id: top

                    x: 36; y: 26
                    width: parent.width - 72
                    height: 40

                    Row {
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 12

                        MorphShape {
                            visible: Theme.style.morph
                            width: 30; height: 30
                            shape: ["cookie9", "clover4", "sunny", "pentagon", "flower", "burst"][win.step]
                            color: Theme.accent
                        }
                        Surface {
                            visible: !Theme.style.morph
                            width: 30; height: 30
                            level: "accent"
                            elevated: false
                            radius: Math.min(Theme.radiusChip, 15)
                            Icon { anchors.centerIn: parent; name: "sparkles"; size: 16; color: Theme.accentFg }
                        }
                        Txt {
                            anchors.verticalCenter: parent.verticalCenter
                            role: "title"
                            text: "cassette"
                        }
                        Txt {
                            anchors.verticalCenter: parent.verticalCenter
                            role: "label"
                            color: Theme.textMuted
                            text: "· bienvenida"
                        }
                    }

                    Btn {
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        variant: "ghost"
                        text: "Saltar"
                        opacity: win.step < win.last ? 1 : 0
                        visible: opacity > 0
                        Behavior on opacity { NumberAnimation { duration: Theme.fast } }
                        onClicked: Panels.finishWelcome()
                    }
                }

                // ----- pages -----------------------------------------------------------------
                Item {
                    id: pages

                    x: 44
                    anchors.top: top.bottom
                    anchors.topMargin: 26
                    anchors.bottom: footer.top
                    anchors.bottomMargin: 18
                    width: parent.width - 88
                    clip: true

                    HelloStep { index: 0; width: pages.width; height: pages.height }
                    StyleStep { index: 1; width: pages.width; height: pages.height }
                    PaletteStep { index: 2; width: pages.width; height: pages.height }
                    LayoutStep { index: 3; width: pages.width; height: pages.height }
                    KeysStep { index: 4; width: pages.width; height: pages.height }
                    DoneStep { index: 5; width: pages.width; height: pages.height }
                }

                // ----- bottom: progress + navigation --------------------------------------
                Item {
                    id: footer

                    x: 36
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 26
                    width: parent.width - 72
                    height: 48

                    StepIndicator {
                        anchors.verticalCenter: parent.verticalCenter
                        count: Panels.welcomeSteps
                        current: win.step
                        onPicked: i => Panels.welcomeStep = i
                    }

                    Row {
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 10

                        Btn {
                            variant: "tonal"
                            icon: "chevronLeft"
                            text: "Atrás"
                            opacity: win.step > 0 ? 1 : 0
                            visible: opacity > 0
                            Behavior on opacity { NumberAnimation { duration: Theme.fast } }
                            onClicked: win.back()
                        }
                        Btn {
                            implicitHeight: 48
                            padding: 26
                            variant: "filled"
                            icon: win.step === win.last ? "check" : ""
                            text: win.step === 0 ? "Empezar" : win.step === win.last ? "Ir al escritorio" : "Siguiente"
                            onClicked: win.next()
                        }
                    }
                }
            }
        }
    }
}
