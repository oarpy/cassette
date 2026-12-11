pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Mpris
import qs.config

// The most relevant MPRIS player (playing first). Demo mode simulates one.
Singleton {
    id: root

    readonly property var players: Mpris.players.values
    readonly property var player: Config.demo ? null : (players.find(p => p.isPlaying) ?? players[0] ?? null)
    readonly property bool available: Config.demo || player !== null

    property bool demoPlaying: true
    property real demoPosition: 102

    readonly property string title: Config.demo ? "Mareas lentas" : (player?.trackTitle || "Sin reproducción")
    readonly property string artist: Config.demo ? "Ruido Blanco" : (player?.trackArtist || "")
    readonly property string album: Config.demo ? "Corrientes" : (player?.trackAlbum || "")
    readonly property string artUrl: Config.demo ? "" : (player?.trackArtUrl || "")
    readonly property bool playing: Config.demo ? demoPlaying : (player?.isPlaying ?? false)
    readonly property real length: Config.demo ? 245 : (player?.length ?? 0)
    readonly property real position: Config.demo ? demoPosition : (player?.position ?? 0)
    readonly property real progress: length > 0 ? Math.min(1, position / length) : 0

    function fmt(s) {
        s = Math.max(0, Math.floor(s));
        return Math.floor(s / 60) + ":" + String(s % 60).padStart(2, "0");
    }

    function toggle() {
        if (Config.demo)
            demoPlaying = !demoPlaying;
        else if (player?.canTogglePlaying)
            player.togglePlaying();
    }

    function next() {
        if (Config.demo)
            demoPosition = 0;
        else if (player?.canGoNext)
            player.next();
    }

    function previous() {
        if (Config.demo)
            demoPosition = 0;
        else if (player?.canGoPrevious)
            player.previous();
    }

    // MPRIS does not push position updates, so poll while playing.
    Timer {
        interval: 1000
        repeat: true
        running: root.playing
        onTriggered: {
            if (Config.demo)
                root.demoPosition = (root.demoPosition + 1) % root.length;
            else
                root.player?.positionChanged();
        }
    }
}
