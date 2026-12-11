import QtQuick
import qs.theme
import qs.components

// Avatar, name, secret field and status line: the card shared by the lock
// screen and the greetd greeter, so both look and fail the same way.
//
// The host owns authentication: it listens to `submitted`, sets `busy`,
// `error` and `hint`, and calls fail() to shake and clear the field.
// Optional bits for the greeter: chevrons to cycle users (`canCycle`), an
// editable name for users that are not listed, and an `extra` slot below
// the field (the session picker).
Surface {
    id: root

    property string name: ""
    property string avatar: ""              // image path; falls back to an icon
    property bool canCycle: false
    property bool nameEditable: false
    property bool busy: false
    property string error: ""
    property string hint: ""
    property string placeholder: "Contraseña"
    property string busyText: "Verificando…"
    property string actionTooltip: "Desbloquear"
    property bool secret: true
    default property alias extra: extraSlot.data
    readonly property alias typedName: nameInput.text

    signal submitted(string text)
    signal cycleUser(int step)
    signal cycleSession(int step)

    function fail(message) {
        error = message;
        input.text = "";
        shake.restart();
        focusInput();
    }
    function focusInput() {
        if (nameEditable && nameInput.text === "")
            nameInput.forceActiveFocus();
        else
            input.forceActiveFocus();
    }
    function submit() {
        if (busy || input.text === "" || (nameEditable && nameInput.text === ""))
            return;
        error = "";
        submitted(input.text);
    }

    width: 400
    height: col.implicitHeight + 52

    property real shakeX: 0
    transform: Translate { x: root.shakeX }

    SequentialAnimation {
        id: shake

        NumberAnimation { target: root; property: "shakeX"; to: -18; duration: 50 }
        NumberAnimation { target: root; property: "shakeX"; to: 16; duration: 70 }
        NumberAnimation { target: root; property: "shakeX"; to: -10; duration: 60 }
        NumberAnimation { target: root; property: "shakeX"; to: 6; duration: 50 }
        NumberAnimation { target: root; property: "shakeX"; to: 0; duration: 50 }
    }

    Column {
        id: col

        x: 26; y: 26
        width: parent.width - 52
        spacing: 14

        // ----- avatar -------------------------------------------------------------
        Item {
            width: 84
            height: 84
            anchors.horizontalCenter: parent.horizontalCenter

            MorphShape {
                anchors.fill: parent
                visible: Theme.style.morph && !photo.ready
                shape: root.busy ? "burst" : root.error ? "pentagon" : "cookie12"
                color: Theme.accentSoft
                spin: root.busy
                spinDuration: 2400
            }
            Surface {
                anchors.fill: parent
                visible: !Theme.style.morph || photo.ready
                level: "soft"
                elevated: false
                radius: Math.min(Theme.radiusControl * 1.6, 42)
                clip: true

                Image {
                    id: photo

                    readonly property bool ready: status === Image.Ready
                    anchors.fill: parent
                    anchors.margins: 3
                    visible: ready
                    source: root.avatar ? "file://" + root.avatar : ""
                    sourceSize: Qt.size(168, 168)
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                }
            }
            Icon {
                visible: !photo.ready
                anchors.centerIn: parent
                name: "user"
                size: 38
                strokeWidth: 1.8
                color: Theme.accentSoftFg
            }
        }

        // ----- name (with optional user cycling) -----------------------------------
        Item {
            width: parent.width
            height: 40

            IconBtn {
                visible: root.canCycle
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                icon: "chevronLeft"
                variant: "ghost"
                size: 36
                tooltip: "Usuario anterior"
                onClicked: root.cycleUser(-1)
            }

            Txt {
                visible: !root.nameEditable
                anchors.centerIn: parent
                width: parent.width - 96
                horizontalAlignment: Text.AlignHCenter
                role: "headline"
                font.pixelSize: Math.round(26 * Math.max(0.75, Theme.style.displayScale))
                text: root.name
            }

            Surface {
                visible: root.nameEditable
                anchors.centerIn: parent
                width: parent.width - 40
                height: 40
                level: "high"
                elevated: false
                inset: true
                radius: Math.min(Theme.radiusControl, 20)

                TextInput {
                    id: nameInput

                    anchors.fill: parent
                    anchors.leftMargin: 16
                    anchors.rightMargin: 16
                    verticalAlignment: TextInput.AlignVCenter
                    horizontalAlignment: TextInput.AlignHCenter
                    color: Theme.text
                    font.family: Theme.fontBody
                    font.pixelSize: 17
                    enabled: !root.busy
                    onAccepted: input.forceActiveFocus()

                    Txt {
                        visible: nameInput.text === ""
                        anchors.centerIn: parent
                        role: "body"
                        color: Theme.textMuted
                        text: "Usuario"
                    }
                }
            }

            IconBtn {
                visible: root.canCycle
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                icon: "chevronRight"
                variant: "ghost"
                size: 36
                tooltip: "Usuario siguiente"
                onClicked: root.cycleUser(1)
            }
        }

        // ----- secret field ------------------------------------------------------------
        Surface {
            width: parent.width
            height: 54
            level: "high"
            elevated: false
            inset: true
            radius: Math.min(Theme.radiusControl, 27)
            borderColor: root.error ? Theme.danger : Theme.outline

            TextInput {
                id: input

                anchors.left: parent.left
                anchors.leftMargin: 18
                anchors.right: go.left
                anchors.rightMargin: 10
                anchors.verticalCenter: parent.verticalCenter
                echoMode: root.secret ? TextInput.Password : TextInput.Normal
                passwordCharacter: Theme.style.key === "terminal" ? "*" : "●"
                color: Theme.text
                font.family: Theme.fontBody
                font.pixelSize: 17
                enabled: !root.busy
                onAccepted: root.submit()
                onTextChanged: if (text !== "") root.error = ""

                Keys.onPressed: event => {
                    if (event.key === Qt.Key_Up || event.key === Qt.Key_Down) {
                        root.cycleSession(event.key === Qt.Key_Up ? -1 : 1);
                        event.accepted = true;
                    } else if (root.canCycle && (event.key === Qt.Key_Tab || event.key === Qt.Key_Backtab)) {
                        root.cycleUser(event.key === Qt.Key_Backtab ? -1 : 1);
                        event.accepted = true;
                    }
                }

                Txt {
                    visible: input.text === ""
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width
                    role: "body"
                    color: Theme.textMuted
                    text: root.busy ? root.busyText : root.placeholder
                }
            }

            IconBtn {
                id: go

                anchors.right: parent.right
                anchors.rightMargin: 6
                anchors.verticalCenter: parent.verticalCenter
                icon: "arrowRight"
                variant: "filled"
                size: 42
                tooltip: root.actionTooltip
                onClicked: root.submit()
            }
        }

        Item {
            id: extraSlot

            width: parent.width
            height: childrenRect.height
            visible: children.length > 0
        }

        Txt {
            anchors.horizontalCenter: parent.horizontalCenter
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
            elide: Text.ElideNone
            role: "label"
            color: root.error ? Theme.danger : Theme.textMuted
            text: root.error || root.hint
        }
    }
}
