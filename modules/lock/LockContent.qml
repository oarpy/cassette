import QtQuick
import Quickshell
import Quickshell.Services.Pam
import qs.config
import qs.theme
import qs.components
import qs.services
import qs.modules.common
import qs.modules.wallpaper

// Lock screen UI. Layout from the style: centred hero or split (clock left,
// login card right).
Item {
    id: root

    property bool exiting: false
    property string error: ""
    property bool busy: false
    readonly property bool split: Theme.style.lock === "split"
    readonly property string user: Config.demo ? "usuario" : (Quickshell.env("USER") || "usuario")

    signal unlocked()
    signal exitFinished()

    // Entrance / exit choreography.
    property real enter: 0
    Component.onCompleted: {
        enterAnim.start();
        input.forceActiveFocus();
    }
    NumberAnimation { id: enterAnim; target: root; property: "enter"; from: 0; to: 1; duration: Theme.slow * 1.5; easing.type: Easing.OutCubic }

    onExitingChanged: if (exiting) exitAnim.start()
    NumberAnimation {
        id: exitAnim
        target: root
        property: "enter"
        to: 0
        duration: Theme.slow
        easing.type: Easing.InCubic
        onFinished: root.exitFinished()
    }

    function submit() {
        if (busy || input.text === "")
            return;
        error = "";
        busy = true;
        if (Config.demo) {
            demoCheck.restart();
            return;
        }
        pam.start();
    }

    function fail(msg) {
        busy = false;
        error = msg;
        input.text = "";
        shake.restart();
    }

    Timer {
        id: demoCheck
        interval: 650
        onTriggered: {
            root.busy = false;
            if (input.text === "mal")
                root.fail("Contraseña incorrecta");
            else
                root.unlocked();
        }
    }

    PamContext {
        id: pam

        config: "login"
        onResponseRequiredChanged: {
            if (responseRequired)
                respond(input.text);
        }
        onCompleted: result => {
            if (result === PamResult.Success)
                root.unlocked();
            else
                root.fail("Contraseña incorrecta");
        }
        onError: root.fail("Error de autenticación")
    }

    // ----- background ---------------------------------------------------------
    Rectangle {
        anchors.fill: parent
        color: Theme.bg
    }
    WallpaperContent {
        anchors.fill: parent
        scale: 1.08 - 0.08 * root.enter
    }
    Rectangle {
        anchors.fill: parent
        color: Theme.alpha(Theme.bg, Theme.style.key === "glass" ? 0.15 : 0.35)
    }

    // ----- clock ------------------------------------------------------------------
    Column {
        id: hero

        x: root.split ? 110 : (root.width - width) / 2
        y: (root.split ? root.height * 0.2 : root.height * 0.12) + Theme.px(60 * (1 - root.enter))
        opacity: root.enter
        spacing: 16

        Txt {
            x: root.split ? 0 : (parent.width - width) / 2
            role: "headline"
            font.weight: Font.Normal
            color: Theme.bgFg
            text: Time.dateLong + " · " + Weather.temperature + "°"
        }

        ClockFace {
            x: root.split ? 0 : (parent.width - width) / 2
            scale_: 1.1
        }

        Row {
            visible: Config.lockShowNotifications && Notifs.count > 0
            x: root.split ? 0 : (parent.width - width) / 2
            spacing: 8

            Repeater {
                model: Notifs.history.slice(0, 3)
                Surface {
                    required property var modelData
                    level: "high"
                    elevated: false
                    width: chip.implicitWidth + 28
                    height: 38
                    radius: Math.min(Theme.radiusChip, 19)
                    Row {
                        id: chip
                        anchors.centerIn: parent
                        spacing: 8
                        Icon { name: modelData.icon || "bell"; size: 16; anchors.verticalCenter: parent.verticalCenter }
                        Txt { role: "label"; text: modelData.app; anchors.verticalCenter: parent.verticalCenter }
                    }
                }
            }
        }
    }

    // ----- login card ---------------------------------------------------------------
    Surface {
        id: card

        width: 400
        height: cardCol.implicitHeight + 52
        x: root.split ? root.width - width - 120 + shakeX : (root.width - width) / 2 + shakeX
        y: root.split ? (root.height - height) / 2 : root.height * 0.6
        opacity: root.enter
        scale: 0.94 + 0.06 * root.enter

        property real shakeX: 0
        SequentialAnimation {
            id: shake
            NumberAnimation { target: card; property: "shakeX"; to: -18; duration: 50 }
            NumberAnimation { target: card; property: "shakeX"; to: 16; duration: 70 }
            NumberAnimation { target: card; property: "shakeX"; to: -10; duration: 60 }
            NumberAnimation { target: card; property: "shakeX"; to: 6; duration: 50 }
            NumberAnimation { target: card; property: "shakeX"; to: 0; duration: 50 }
        }

        Column {
            id: cardCol

            x: 26; y: 26
            width: parent.width - 52
            spacing: 14

            Item {
                width: 84
                height: 84
                anchors.horizontalCenter: parent.horizontalCenter

                MorphShape {
                    anchors.fill: parent
                    visible: Theme.style.morph
                    shape: root.busy ? "burst" : root.error ? "pentagon" : "cookie12"
                    color: Theme.accentSoft
                    spin: root.busy
                    spinDuration: 2400
                }
                Surface {
                    anchors.fill: parent
                    visible: !Theme.style.morph
                    level: "soft"
                    elevated: false
                    radius: Math.min(Theme.radiusControl * 1.6, 42)
                }
                Icon {
                    anchors.centerIn: parent
                    name: "user"
                    size: 38
                    strokeWidth: 1.8
                    color: Theme.accentSoftFg
                }
            }

            Txt {
                anchors.horizontalCenter: parent.horizontalCenter
                role: "headline"
                font.pixelSize: Math.round(26 * Math.max(0.75, Theme.style.displayScale))
                text: root.user
            }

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
                    echoMode: TextInput.Password
                    passwordCharacter: Theme.style.key === "terminal" ? "*" : "●"
                    color: Theme.text
                    font.family: Theme.fontBody
                    font.pixelSize: 17
                    enabled: !root.busy
                    onAccepted: root.submit()

                    Txt {
                        visible: input.text === ""
                        anchors.verticalCenter: parent.verticalCenter
                        role: "body"
                        color: Theme.textMuted
                        text: root.busy ? "Verificando…" : "Contraseña"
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
                    tooltip: "Desbloquear"
                    onClicked: root.submit()
                }
            }

            Txt {
                anchors.horizontalCenter: parent.horizontalCenter
                role: "label"
                color: root.error ? Theme.danger : Theme.textMuted
                text: root.error || (Config.demo ? "Demo: cualquier contraseña desbloquea, «mal» falla" : "O usá el lector de huellas")
            }
        }
    }

    // ----- footer -------------------------------------------------------------------------
    MediaCard {
        visible: Config.lockShowMedia && Media.available
        compact: true
        width: 380
        x: 40
        y: root.height - height - 36
        opacity: root.enter
    }

    Row {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 36
        spacing: 8
        opacity: root.enter

        IconBtn { icon: "sleep"; tooltip: "Suspender"; onClicked: Power.run(["systemctl", "suspend"]) }
        IconBtn { icon: "restart"; tooltip: "Reiniciar"; onClicked: Power.reboot() }
        IconBtn { icon: "power"; tooltip: "Apagar"; variant: "filled"; onClicked: Power.poweroff() }
    }
}
