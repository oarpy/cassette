import QtQuick
import Quickshell
import qs.theme
import qs.components
import qs.services

Step {
    id: step

    eyebrow: "Paso 4 · Atajos"
    title: "Todo a mano"
    sub: "cassette no se apropia del teclado: estos son los atajos sugeridos. Copialos y pegalos en la configuración de tu compositor."

    readonly property bool hyprland: Compositor.backend !== "umbriel"
    readonly property string ipc: "qs -c cassette ipc call cassette"
    readonly property var binds: [
        { keys: ["Super", "Espacio"], action: "Lanzador", cmd: "launcher", hypr: "SUPER, SPACE" },
        { keys: ["Super", "V"], action: "Portapapeles", cmd: "clipboard", hypr: "SUPER, V" },
        { keys: ["Super", "A"], action: "Centro de control", cmd: "controlCenter", hypr: "SUPER, A" },
        { keys: ["Super", "L"], action: "Bloquear", cmd: "lock", hypr: "SUPER, L" },
        { keys: ["Super", ","], action: "Ajustes", cmd: "settings style", hypr: "SUPER, comma" },
        { keys: ["Super", "Shift", "S"], action: "Siguiente estilo", cmd: "nextStyle", hypr: "SUPER SHIFT, S" },
        { keys: ["Super", "Shift", "P"], action: "Siguiente paleta", cmd: "nextPalette", hypr: "SUPER SHIFT, P" }
    ]

    // What the copy button puts on the clipboard, ready to paste.
    function snippet() {
        if (hyprland) {
            const lines = ["exec-once = qs -c cassette", "", "$cassette = " + ipc];
            for (const b of binds)
                lines.push("bind = " + b.hypr + ", exec, $cassette " + b.cmd);
            return lines.join("\n") + "\n";
        }
        return binds.map(b => "# " + b.keys.join("+") + " → " + b.action + "\n" + ipc + " " + b.cmd).join("\n") + "\n";
    }

    property bool copied: false

    Timer {
        id: copiedReset
        interval: 2200
        onTriggered: step.copied = false
    }

    Column {
        width: parent.width
        spacing: 22

        Grid {
            id: grid

            width: parent.width
            columns: 2
            columnSpacing: 18
            rowSpacing: 10

            Repeater {
                model: step.binds

                Surface {
                    required property var modelData
                    required property int index

                    width: (grid.width - grid.columnSpacing) / 2
                    height: 52
                    level: "high"
                    elevated: false
                    opacity: step.at(3 + index * 0.5)
                    transform: Translate { x: Theme.px((index % 2 ? 1 : -1) * 18 * (1 - step.at(3 + index * 0.5))) }

                    Row {
                        x: 12
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 6

                        Repeater {
                            model: modelData.keys
                            Keycap { required property string modelData; key: modelData }
                        }
                    }

                    Txt {
                        anchors.right: parent.right
                        anchors.rightMargin: 16
                        anchors.verticalCenter: parent.verticalCenter
                        role: "body"
                        text: modelData.action
                    }
                }
            }
        }

        Row {
            spacing: 16
            opacity: step.at(8)
            transform: Translate { y: Theme.px(14 * (1 - step.at(8))) }

            Btn {
                variant: step.copied ? "tonal" : "filled"
                icon: step.copied ? "check" : "clipboard"
                text: step.copied ? "Copiado" : step.hyprland ? "Copiar para hyprland.conf" : "Copiar comandos para Umbriel"
                onClicked: {
                    Quickshell.execDetached(["wl-copy", step.snippet()]);
                    step.copied = true;
                    copiedReset.restart();
                }
            }

            Txt {
                anchors.verticalCenter: parent.verticalCenter
                role: "mono"
                color: Theme.textMuted
                text: step.hyprland ? "exec-once = qs -c cassette  ·  bind = …" : step.ipc + " <función>"
            }
        }
    }
}
