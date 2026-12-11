import QtQuick
import qs.config
import qs.theme
import qs.components
import qs.services
import qs.modules.common
import qs.modules.wallpaper

// Login screen for greetd. Same composition as the lock screen (centred hero
// or split, per style) so logging in and unlocking feel like one place.
// When greetd accepts the credentials the scene plays out and fades to black
// before the session starts.
Item {
    id: root

    property bool primary: true
    readonly property bool split: Theme.style.lock === "split"
    readonly property bool leaving: Greeter.phase === "ready" || Greeter.phase === "launching" || Greeter.phase === "launched"

    property real enter: 0
    Component.onCompleted: {
        enterAnim.start();
        if (primary)
            card.focusInput();
    }
    NumberAnimation { id: enterAnim; target: root; property: "enter"; from: 0; to: 1; duration: Theme.slow * 1.5; easing.type: Easing.OutCubic }

    Connections {
        target: Greeter
        enabled: root.primary

        function onFailed(message) { card.fail(message); }
        function onReadyToStart() { exitAnim.start(); }
        function onPromptChanged() { if (Greeter.prompt) card.focusInput(); }
    }

    // Exit: the scene recedes, then black, then the session starts.
    SequentialAnimation {
        id: exitAnim

        NumberAnimation { target: root; property: "enter"; to: 0; duration: Theme.slow; easing.type: Easing.InCubic }
        NumberAnimation { target: curtain; property: "opacity"; to: 1; duration: Theme.normal }
        ScriptAction { script: Greeter.start() }
    }

    // Demo preview inside a normal session: Esc closes it instead of trapping
    // the keyboard. A real greeter has nowhere to go back to, so it ignores Esc.
    Shortcut {
        enabled: Config.demo && root.primary
        sequence: "Escape"
        onActivated: Qt.quit()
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

    // ----- clock -----------------------------------------------------------------
    Column {
        id: hero

        visible: root.primary
        x: root.split ? 110 : (root.width - width) / 2
        y: (root.split ? root.height * 0.2 : root.height * 0.12) + Theme.px(60 * (1 - root.enter))
        opacity: root.enter
        spacing: 16

        Txt {
            x: root.split ? 0 : (parent.width - width) / 2
            role: "headline"
            font.weight: Font.Normal
            color: Theme.bgFg
            text: Time.dateLong + (Greeter.hostname ? " · " + Greeter.hostname : "")
        }

        ClockFace {
            x: root.split ? 0 : (parent.width - width) / 2
            // Short screens (≤ 800 px) get a smaller clock so the card fits below.
            scale_: root.height > 800 ? 1.1 : 0.85
        }
    }

    // ----- login card --------------------------------------------------------------
    LoginCard {
        id: card

        visible: root.primary
        x: root.split ? root.width - width - 120 : (root.width - width) / 2
        // Below the clock, but never past the bottom edge on short screens.
        y: root.split ? (root.height - height) / 2
            : Math.min(Math.max(root.height * 0.56, hero.y + hero.height + 24), root.height - height - 40)
        opacity: root.enter
        scale: 0.94 + 0.06 * root.enter

        name: Greeter.displayName
        avatar: Greeter.avatar
        canCycle: Greeter.users.length > 1
        nameEditable: Greeter.users.length === 0
        busy: Greeter.busy
        secret: Greeter.prompt === ""
        placeholder: Greeter.prompt || "Contraseña"
        busyText: root.leaving && Greeter.session ? "Iniciando " + Greeter.session.name + "…" : "Verificando…"
        actionTooltip: "Iniciar sesión"
        hint: Greeter.message || ((Greeter.sessions.length > 1 ? "↑ ↓ cambian la sesión" : "") + (Greeter.users.length > 1 ? "  ·  Tab cambia el usuario" : ""))

        onSubmitted: text => {
            if (nameEditable)
                Greeter.manualUser = typedName;
            Greeter.login(text);
        }
        onCycleUser: step => Greeter.cycleUser(step)
        onCycleSession: step => picker.cycle(step)

        SessionPicker {
            id: picker
            width: parent.width
        }
    }

    // ----- footer -------------------------------------------------------------------------
    Row {
        visible: root.primary
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        anchors.margins: 36
        spacing: 8
        opacity: root.enter

        Chip {
            visible: Greeter.keyboard !== ""
            icon: "keyboard"
            text: Greeter.keyboard
        }
        Chip {
            visible: Greeter.simulated
            icon: "info"
            text: "Demo: cualquier contraseña entra, «mal» falla"
        }
    }

    Row {
        visible: root.primary
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 36
        spacing: 8
        opacity: root.enter

        IconBtn { icon: "sleep"; tooltip: "Suspender"; onClicked: Power.run(["systemctl", "suspend"]) }
        IconBtn { icon: "restart"; tooltip: "Reiniciar"; onClicked: Power.reboot() }
        IconBtn { icon: "power"; tooltip: "Apagar"; variant: "filled"; onClicked: Power.poweroff() }
    }

    // ----- curtain -------------------------------------------------------------------------
    Rectangle {
        id: curtain

        anchors.fill: parent
        color: "black"
        opacity: 0

        Txt {
            anchors.centerIn: parent
            role: "title"
            color: "#d0d0d0"
            visible: root.primary && Greeter.session !== null
            text: "Iniciando " + (Greeter.session ? Greeter.session.name : "") + "…"
        }
    }
}
