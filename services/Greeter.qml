pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Greetd
import qs.config

// Login state for the greetd greeter (greeter.qml). No UI.
//
// Flow: login(password) → createSession(user) → greetd asks for the secret →
// respond → readyToLaunch. The UI then plays its exit animation and calls
// start(), which launches the chosen Wayland session and quits.
// Extra PAM prompts (OTP, "touch the key"…) surface as `prompt`/`message`.
//
// Users come from /etc/passwd (uid 1000–59999 with a real shell), sessions
// from the wayland-sessions directories. The last user and session are
// remembered in $CASSETTE_GREETER_STATE/state.json.
// Overrides for tests: CASSETTE_GREETER_PASSWD, CASSETTE_GREETER_SESSIONS.
Singleton {
    id: root

    readonly property string stateDir: Quickshell.env("CASSETTE_GREETER_STATE") || "/var/lib/cassette-greeter"
    readonly property string passwdFile: Quickshell.env("CASSETTE_GREETER_PASSWD") || "/etc/passwd"
    readonly property string sessionDirs: Quickshell.env("CASSETTE_GREETER_SESSIONS")
        || "/usr/share/wayland-sessions:/usr/local/share/wayland-sessions:/run/current-system/sw/share/wayland-sessions"
    readonly property string keyboard: Quickshell.env("CASSETTE_GREETER_KB") || ""
    // Demo without overrides: fixed users and sessions so screenshots match everywhere.
    readonly property bool fixtures: Config.demo && !Quickshell.env("CASSETTE_GREETER_PASSWD")

    // Real greetd when its socket is there; a scripted one in demo mode.
    readonly property bool available: Greetd.available
    readonly property bool simulated: !available && Config.demo

    property var users: []          // [{ name, realName, home }]
    property var sessions: []       // [{ name, exec, desktop, file }]
    property int userIndex: 0
    property int sessionIndex: 0
    property string manualUser: ""  // typed when the user is not listed

    readonly property var current: users.length ? users[Math.min(userIndex, users.length - 1)] : null
    readonly property string userName: current ? current.name : manualUser
    readonly property string displayName: current ? (current.realName || current.name) : ""
    readonly property var session: sessions.length ? sessions[Math.min(sessionIndex, sessions.length - 1)] : null
    // AccountsService keeps a world-readable copy of each user's picture.
    property string avatar: ""
    onUserNameChanged: avatarProbe.running = true

    // Authentication state for the UI.
    property bool busy: false
    property string error: ""
    property string message: ""     // informational PAM text (fingerprint, key…)
    property string prompt: ""      // non-empty while greetd waits for an extra answer
    property string phase: "idle"   // idle | auth | ready | launching | launched

    property string pendingSecret: ""
    property bool secretSent: false

    signal failed(string message)
    signal readyToStart()

    function cycleUser(step) {
        if (users.length > 1)
            userIndex = (userIndex + step + users.length) % users.length;
        resetAuth();
    }
    function cycleSession(step) {
        if (sessions.length > 1)
            sessionIndex = (sessionIndex + step + sessions.length) % sessions.length;
    }
    function selectUser(name) {
        const i = users.findIndex(u => u.name === name);
        if (i >= 0)
            userIndex = i;
    }
    function selectSession(name) {
        const i = sessions.findIndex(s => s.name === name);
        if (i >= 0)
            sessionIndex = i;
    }

    // One entry point for the secret field: the password first, then any
    // extra prompt greetd raises afterwards.
    function login(secret) {
        if (busy && prompt === "")
            return;
        error = "";
        if (prompt !== "") {
            prompt = "";
            busy = true;
            if (available)
                Greetd.respond(secret);
            return;
        }
        if (!userName) {
            fail("Escribí un usuario");
            return;
        }
        if (!session) {
            fail("No encontré sesiones de Wayland instaladas");
            return;
        }
        busy = true;
        phase = "auth";
        message = "";
        pendingSecret = secret;
        secretSent = false;
        if (simulated) {
            demoAuth.restart();
        } else if (!available) {
            fail("greetd no está disponible (falta GREETD_SOCK)");
        } else {
            if (Greetd.state !== GreetdState.Inactive)
                Greetd.cancelSession();
            Greetd.createSession(userName);
        }
    }

    function start() {
        if (phase !== "ready" || !session)
            return;
        phase = "launching";
        // A demo preview must not touch the real greeter's memory.
        if (!simulated) {
            memory.lastUser = userName;
            memory.lastSession = session.name;
        }
        const cmd = ["/bin/sh", "-c", "exec " + session.exec];
        const env = [
            "XDG_SESSION_TYPE=wayland",
            "XDG_SESSION_DESKTOP=" + session.desktop.toLowerCase(),
            "XDG_CURRENT_DESKTOP=" + session.desktop
        ];
        if (simulated) {
            console.info("cassette-greeter: demo launch", JSON.stringify(cmd), JSON.stringify(env));
            phase = "launched";
            return;
        }
        Greetd.launch(cmd, env, true);
    }

    function fail(text) {
        busy = false;
        phase = "idle";
        prompt = "";
        pendingSecret = "";
        error = text;
        failed(text);
    }

    function resetAuth() {
        if (available && Greetd.state !== GreetdState.Inactive)
            Greetd.cancelSession();
        busy = false;
        phase = "idle";
        prompt = "";
        message = "";
        error = "";
        pendingSecret = "";
    }

    function status() {
        return {
            available: available,
            simulated: simulated,
            phase: phase,
            user: userName,
            session: session ? session.name : "",
            users: users.map(u => u.name),
            sessions: sessions.map(s => s.name),
            keyboard: keyboard,
            error: error
        };
    }

    Connections {
        target: Greetd

        function onAuthMessage(message, error, responseRequired, echoResponse) {
            if (responseRequired && !root.secretSent && !echoResponse) {
                root.secretSent = true;
                Greetd.respond(root.pendingSecret);
                root.pendingSecret = "";
            } else if (responseRequired) {
                // A second question (OTP, confirmation…): hand it to the UI.
                root.busy = false;
                root.prompt = message.trim().replace(/:$/, "");
            } else if (error) {
                root.error = message;
            } else {
                root.message = message;
            }
        }
        function onAuthFailure(message) {
            Greetd.cancelSession();
            root.fail("Contraseña incorrecta");
        }
        function onReadyToLaunch() {
            root.busy = true;
            root.phase = "ready";
            root.readyToStart();
        }
        function onLaunched() {
            root.phase = "launched";
        }
        function onError(error) {
            root.fail("greetd: " + error);
        }
    }

    // Demo: any password works except "mal"; mirrors the lock screen.
    Timer {
        id: demoAuth

        interval: 700
        onTriggered: {
            if (root.pendingSecret === "mal") {
                root.fail("Contraseña incorrecta");
                return;
            }
            root.pendingSecret = "";
            root.phase = "ready";
            root.readyToStart();
        }
    }

    Process {
        id: avatarProbe

        readonly property string candidate: "/var/lib/AccountsService/icons/" + root.userName
        command: ["test", "-r", candidate]
        onExited: code => root.avatar = code === 0 && root.userName ? candidate : ""
    }

    // ----- host -------------------------------------------------------------------
    property string hostname: fixtures ? "cassette" : ""

    FileView {
        path: root.fixtures ? "" : "/etc/hostname"
        onLoaded: root.hostname = text().trim()
    }

    // ----- users ----------------------------------------------------------------
    FileView {
        id: passwd

        path: root.fixtures ? "" : root.passwdFile
        onLoaded: root.users = root.parsePasswd(text())
        onLoadFailed: root.users = []
    }

    function parsePasswd(raw) {
        const noLogin = /(nologin|false|sync|shutdown|halt)$/;
        return raw.split("\n").map(l => l.split(":")).filter(f => {
            const uid = parseInt(f[2]);
            return f.length >= 7 && uid >= 1000 && uid < 60000 && !noLogin.test(f[6]);
        }).map(f => ({ name: f[0], realName: (f[4] || "").split(",")[0], home: f[5] }));
    }

    // ----- sessions -------------------------------------------------------------
    Process {
        id: sessionScan

        running: !root.fixtures
        command: ["sh", "-c", `IFS=:
for d in $0; do
  for f in "$d"/*.desktop; do
    [ -f "$f" ] || continue
    grep -qi '^Hidden=true' "$f" && continue
    v() { grep -m1 "^$1=" "$f" | cut -d= -f2-; }
    printf '%s\\t%s\\t%s\\t%s\\n' "$f" "$(v Name)" "$(v Exec)" "$(v DesktopNames)"
  done
done`, root.sessionDirs]
        stdout: StdioCollector {
            onStreamFinished: root.sessions = root.parseSessions(text)
        }
    }

    function parseSessions(raw) {
        const seen = {};
        const list = [];
        for (const line of raw.split("\n")) {
            const [file, name, exec, desktopNames] = line.split("\t");
            if (!name || !exec || seen[name])
                continue;
            seen[name] = true;
            const id = file.split("/").pop().replace(/\.desktop$/, "");
            list.push({
                name: name,
                // Field codes (%U, %f…) make no sense for a session command.
                exec: exec.replace(/\s%[a-zA-Z]/g, ""),
                desktop: (desktopNames || id).split(";")[0],
                file: file
            });
        }
        return list;
    }

    // ----- memory -----------------------------------------------------------------
    FileView {
        id: memoryFile

        path: root.stateDir + "/state.json"
        printErrors: false   // missing on first boot; written on the first login
        onAdapterUpdated: writeAdapter()
        onLoaded: root.restore()

        JsonAdapter {
            id: memory

            property string lastUser: ""
            property string lastSession: ""
        }
    }

    // Restore the last choice whenever the lists or the memory arrive.
    function restore() {
        if (memory.lastUser)
            selectUser(memory.lastUser);
        if (memory.lastSession)
            selectSession(memory.lastSession);
    }
    onUsersChanged: restore()
    onSessionsChanged: restore()

    Component.onCompleted: {
        if (!fixtures)
            return;
        users = [{ name: "adrian", realName: "Adrián", home: "/home/adrian" }, { name: "invitado", realName: "Invitado", home: "/home/invitado" }];
        sessions = [{ name: "Hyprland", exec: "Hyprland", desktop: "Hyprland", file: "" }, { name: "Umbriel", exec: "umbriel", desktop: "Umbriel", file: "" }, { name: "Sway", exec: "sway", desktop: "sway", file: "" }];
    }
}
