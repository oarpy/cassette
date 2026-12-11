pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Pipewire
import qs.config

// Default PipeWire sink/source. Falls back to an in-memory value in demo mode
// or when PipeWire is not running.
Singleton {
    id: root

    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property PwNode source: Pipewire.defaultAudioSource
    readonly property bool available: !Config.demo && sink !== null && sink.ready

    property real demoVolume: 0.45
    property bool demoMuted: false

    readonly property real volume: available ? (sink.audio?.volume ?? 0) : demoVolume
    readonly property bool muted: available ? (sink.audio?.muted ?? false) : demoMuted
    readonly property bool micMuted: !Config.demo && source?.ready ? (source.audio?.muted ?? false) : false
    readonly property string deviceName: available ? (sink.description || sink.nickname || sink.name) : "Altavoces internos"

    // Emitted for user-visible changes only (drives the OSD).
    signal changed()

    function setVolume(v) {
        v = Math.max(0, Math.min(1.5, v));
        if (available) {
            sink.audio.muted = false;
            sink.audio.volume = v;
        } else {
            demoVolume = v;
            demoMuted = false;
        }
        changed();
    }

    function toggleMute() {
        if (available)
            sink.audio.muted = !sink.audio.muted;
        else
            demoMuted = !demoMuted;
        changed();
    }

    function toggleMic() {
        if (!Config.demo && source?.ready)
            source.audio.muted = !source.audio.muted;
    }

    PwObjectTracker {
        objects: [root.sink, root.source].filter(n => n !== null)
    }
}
