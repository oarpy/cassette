pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.config

// Application index from .desktop entries with a small fuzzy ranking.
Singleton {
    id: root

    readonly property var demoApps: [
        { id: "firefox", name: "Navegador", icon: "globe", category: "Internet", comment: "Navegar la web" },
        { id: "wezterm", name: "Terminal", icon: "terminal", category: "Desarrollo", comment: "Emulador de terminal" },
        { id: "nautilus", name: "Archivos", icon: "folder", category: "Sistema", comment: "Explorar carpetas" },
        { id: "thunderbird", name: "Correo", icon: "mail", category: "Internet", comment: "Leer y escribir correo" },
        { id: "rhythmbox", name: "Música", icon: "music", category: "Multimedia", comment: "Tu biblioteca" },
        { id: "mpv", name: "Vídeos", icon: "play", category: "Multimedia", comment: "Reproductor" },
        { id: "editor", name: "Editor", icon: "note", category: "Desarrollo", comment: "Editor de texto" },
        { id: "calc", name: "Calculadora", icon: "grid", category: "Sistema", comment: "Cálculos rápidos" },
        { id: "calendar", name: "Calendario", icon: "calendar", category: "Internet", comment: "Agenda" },
        { id: "settings", name: "Ajustes", icon: "settings", category: "Sistema", comment: "Ajustes de cassette" },
        { id: "monitor", name: "Monitor", icon: "monitor", category: "Sistema", comment: "Procesos y recursos" },
        { id: "images", name: "Imágenes", icon: "image", category: "Multimedia", comment: "Visor de imágenes" }
    ]

    readonly property var entries: {
        const real = DesktopEntries.applications.values.filter(e => !e.noDisplay);
        if (Config.demo || real.length === 0)
            return demoApps;
        return real.map(e => ({
            id: e.id, name: e.name, icon: "", iconName: e.icon, category: (e.categories ?? [])[0] ?? "",
            comment: e.comment || e.genericName || "", entry: e
        })).sort((a, b) => a.name.localeCompare(b.name));
    }

    function score(app, q) {
        const name = app.name.toLowerCase();
        if (name.startsWith(q)) return 3;
        if (name.includes(q)) return 2;
        let i = 0;
        for (const c of name)
            if (c === q[i]) i++;
        return i === q.length ? 1 : (app.comment.toLowerCase().includes(q) ? 0.5 : 0);
    }

    function search(query) {
        const q = query.trim().toLowerCase();
        if (!q)
            return entries;
        return entries.map(a => ({ a, s: score(a, q) })).filter(x => x.s > 0).sort((x, y) => y.s - x.s).map(x => x.a);
    }

    function launch(app) {
        if (app.id === "settings") {
            Qt.callLater(() => Panels.openSettings("style"));
            return;
        }
        if (app.entry)
            app.entry.execute();
    }

    function byId(id) {
        const q = id.toLowerCase().replace(/\.desktop$/, "");
        return entries.find(a => {
            const e = a.id.toLowerCase().replace(/\.desktop$/, "");
            return e === q || q.includes(e) || e.includes(q);
        }) ?? null;
    }

    // Pinned apps for the dock / taskbar, resolved against the index.
    readonly property var pinned: Config.pinnedApps.map(id => byId(id)).filter(a => a !== null)

    function isRunning(app) {
        if (Config.demo)
            return ["wezterm", "nautilus", "firefox"].includes(app.id);
        const id = app.id.toLowerCase().replace(/\.desktop$/, "");
        return ToplevelManager.toplevels.values.some(t => {
            const a = (t.appId || "").toLowerCase();
            return a && (id.includes(a) || a.includes(id.split(".").pop()));
        });
    }
}
