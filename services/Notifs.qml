pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import qs.config

// Freedesktop notification server.
//
// The UI never touches Notification objects directly: every notification is
// copied into plain entries ({ uid, app, summary, body, icon, time, urgency,
// actions }) so demo data and real data render through the same delegates.
Singleton {
    id: root

    property var history: []     // newest first
    property var popups: []      // currently visible popups
    property int nextUid: 1
    readonly property int count: history.length

    signal posted(var entry)

    function push(entry) {
        entry.uid = nextUid++;
        entry.time = entry.time ?? new Date();
        history = [entry].concat(history).slice(0, 50);
        if (!Config.dnd || entry.urgency === "critical")
            popups = [entry].concat(popups).slice(0, 4);
        posted(entry);
        return entry.uid;
    }

    function dismissPopup(uid) {
        popups = popups.filter(e => e.uid !== uid);
    }

    function remove(uid) {
        const e = history.find(x => x.uid === uid);
        e?.ref?.dismiss();
        history = history.filter(x => x.uid !== uid);
        dismissPopup(uid);
    }

    function clear() {
        for (const e of history)
            e.ref?.dismiss();
        history = [];
        popups = [];
    }

    function invoke(uid, actionId) {
        const e = history.find(x => x.uid === uid);
        const action = e?.ref?.actions?.find(a => a.identifier === actionId);
        action?.invoke();
        remove(uid);
    }

    function relative(date) {
        const s = Math.round((Date.now() - date.getTime()) / 1000);
        if (s < 60) return "ahora";
        if (s < 3600) return Math.round(s / 60) + " min";
        return Math.round(s / 3600) + " h";
    }

    // Sample notifications for demo mode and for `qs ipc call cassette testNotify`.
    function demo(kind) {
        const samples = {
            calendar: { app: "Calendario", icon: "calendar", summary: "Revisión de diseño en 30 min", body: "Sala 2 · Llevar las pruebas del nuevo centro de control.", actions: [{ id: "join", label: "Unirme" }, { id: "snooze", label: "Posponer" }] },
            message: { app: "Mensajes", icon: "chat", summary: "Lucía M.", body: "¿Subiste los cambios del launcher?", actions: [{ id: "reply", label: "Responder" }] },
            download: { app: "Descargas", icon: "download", summary: "Descarga completada", body: "dms-2.1.4-x86_64.tar.zst · 48 MB", actions: [] },
            system: { app: "Sistema", icon: "restart", summary: "Hay una actualización de cassette", body: "Reiniciá el shell para aplicarla.", urgency: "critical", actions: [{ id: "restart", label: "Reiniciar shell" }] }
        };
        const s = samples[kind] ?? samples.message;
        return push(Object.assign({ urgency: "normal" }, JSON.parse(JSON.stringify(s))));
    }

    Component.onCompleted: {
        if (Config.demo) {
            demo("download");
            demo("message");
            popups = [];
        }
    }

    NotificationServer {
        keepOnReload: false
        actionsSupported: true
        bodySupported: true
        imageSupported: true
        persistenceSupported: true

        onNotification: n => {
            n.tracked = true;
            root.push({
                ref: n,
                app: n.appName || "Aplicación",
                icon: "bell",
                image: n.image || n.appIcon || "",
                summary: n.summary,
                body: n.body,
                urgency: n.urgency === NotificationUrgency.Critical ? "critical" : "normal",
                actions: n.actions.map(a => ({ id: a.identifier, label: a.text }))
            });
        }
    }
}
