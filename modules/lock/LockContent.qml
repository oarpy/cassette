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
    property bool busy: false
    property string password: ""
    readonly property bool split: Theme.style.lock === "split"
    readonly property string user: Config.demo ? "usuario" : (Quickshell.env("USER") || "usuario")

    signal unlocked()
    signal exitFinished()

    // Entrance / exit choreography.
    property real enter: 0
    Component.onCompleted: {
        enterAnim.start();
        card.focusInput();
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

    function submit(text) {
        if (busy)
            return;
        password = text;
        busy = true;
        if (Config.demo) {
            demoCheck.restart();
            return;
        }
        pam.start();
    }

    function fail(msg) {
        busy = false;
        password = "";
        card.fail(msg);
    }

    Timer {
        id: demoCheck
        interval: 650
        onTriggered: {
            root.busy = false;
            if (root.password === "mal")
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
                respond(root.password);
        }
        onCompleted: result => {
            root.password = "";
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
            // Short screens (≤ 800 px) get a smaller clock so the card fits below.
            scale_: root.height > 800 ? 1.1 : 0.85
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
    LoginCard {
        id: card

        x: root.split ? root.width - width - 120 : (root.width - width) / 2
        // Below the clock block, but never past the bottom edge on short screens.
        y: root.split ? (root.height - height) / 2
            : Math.min(Math.max(root.height * 0.6, hero.y + hero.height + 24), root.height - height - 40)
        opacity: root.enter
        scale: 0.94 + 0.06 * root.enter
        name: root.user
        busy: root.busy
        hint: Config.demo ? "Demo: cualquier contraseña desbloquea, «mal» falla" : "O usá el lector de huellas"
        onSubmitted: text => root.submit(text)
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
