import QtQuick
import Quickshell
import Quickshell.Io
import qs.config
import qs.theme
import qs.services

// Commands for the greeter (greeter.qml):
//   qs -p greeter.qml ipc call cassette-greeter <function> [args]
// Used by the test harness; login() only works in demo mode, so the IPC
// socket can never be used to type a password into a real greetd.
Scope {
    IpcHandler {
        target: "cassette-greeter"

        function status(): string { return JSON.stringify(Greeter.status()); }
        function setStyle(key: string): void { Config.style = key; }
        function setPalette(palette: string): void { Config.palette = palette; }
        function selectUser(name: string): void { Greeter.selectUser(name); }
        function selectSession(name: string): void { Greeter.selectSession(name); }
        function cycleSession(step: int): void { Greeter.cycleSession(step); }
        function login(secret: string): string {
            if (!Config.demo)
                return "solo en modo demo";
            Greeter.login(secret);
            return "ok";
        }
    }
}
