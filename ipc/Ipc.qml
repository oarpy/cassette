import QtQuick
import Quickshell
import Quickshell.Io
import qs.config
import qs.theme
import qs.services

// Command surface for keybinds and scripts:
//   qs -c cassette ipc call cassette <function> [args]
// Run `qs ipc show` for the full, typed list.
Scope {
    IpcHandler {
        target: "cassette"

        // Appearance
        function setStyle(key: string): string {
            if (!Theme.styles.some(s => s.key === key))
                return "estilos: " + Theme.styles.map(s => s.key).join(", ");
            Config.style = key;
            return "ok";
        }
        function setPalette(palette: string): void { Config.palette = palette; }
        function nextStyle(): void { Theme.cycleStyle(1); }
        function nextPalette(): void { Theme.cyclePalette(1); }
        function setWallpaper(path: string): void {
            Config.wallpaper = path;
            Config.wallpaperMode = "image";
            Matugen.generate(path);
        }
        function matugen(path: string): void { Matugen.generate(path); }
        function status(): string {
            return JSON.stringify({ style: Config.style, palette: Config.palette, backend: Compositor.backend, matugen: Matugen.ready, welcome: Panels.welcome });
        }

        // Panels
        function launcher(): void { Panels.toggleLauncher("apps"); }
        function clipboard(): void { Panels.toggleLauncher("clipboard"); }
        function controlCenter(): void { Panels.toggleControlCenter(); }
        function settings(page: string): void { Panels.openSettings(page || "style"); }
        function closeSettings(): void { Panels.settings = false; }
        function closeAll(): void { Panels.closeAll(); }

        // First-run wizard: reopen it, or jump to a step (0–5).
        function welcome(): void { Panels.openWelcome(0); }
        function welcomeStep(index: int): void { Panels.openWelcome(index); }
        function closeWelcome(): void { Panels.finishWelcome(); }

        // greetd greeter: copy the current look to it now.
        function syncGreeter(): string {
            return GreeterSync.sync() ? "ok" : "el greeter no está instalado (" + GreeterSync.themeDir + ")";
        }

        // Session
        function lock(): void { Power.lock(); }
        function unlock(): void { if (Config.demo) Power.locked = false; }

        // Media keys & OSD
        function volume(delta: real): void { Audio.setVolume(Audio.volume + delta); }
        function mute(): void { Audio.toggleMute(); }
        function brightness(delta: real): void { Brightness.set(Brightness.value + delta); }

        // Notifications
        function testNotify(kind: string): void { Notifs.demo(kind || "message"); }
        function clearNotifications(): void { Notifs.clear(); }
        function dnd(): void { Config.dnd = !Config.dnd; }

        // Workspaces
        function workspace(index: int): void { Compositor.switchTo(index); }
    }
}
