pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Persistent user configuration.
//
// Stored as JSON in $CASSETTE_CONFIG_DIR (defaults to ~/.config/cassette).
// The file is watched, so editing it by hand reloads the shell live, and every
// change made from the UI is written back immediately.
Singleton {
    id: root

    readonly property string home: Quickshell.env("HOME") || "/tmp"
    readonly property string dir: Quickshell.env("CASSETTE_CONFIG_DIR")
        || ((Quickshell.env("XDG_CONFIG_HOME") || home + "/.config") + "/cassette")
    readonly property string cacheDir: Quickshell.env("CASSETTE_CACHE_DIR")
        || ((Quickshell.env("XDG_CACHE_HOME") || home + "/.cache") + "/cassette")

    // Demo mode feeds every service with deterministic fake data. Used for
    // screenshots, recordings and development outside a real session.
    readonly property bool demo: Quickshell.env("CASSETTE_DEMO") === "1"

    // True once config.json has been read (or found missing). Values read
    // before that are the defaults, so one-shot decisions must wait for it.
    property bool loaded: false

    // Appearance
    property alias style: adapter.style
    property alias palette: adapter.palette
    property alias wallpaper: adapter.wallpaper
    property alias wallpaperMode: adapter.wallpaperMode
    property alias wallpaperDir: adapter.wallpaperDir

    // Layout
    property alias barPosition: adapter.barPosition
    property alias workspaceCount: adapter.workspaceCount
    property alias showSeconds: adapter.showSeconds
    property alias clock24h: adapter.clock24h
    property alias dockEnabled: adapter.dockEnabled
    property alias dockIconSize: adapter.dockIconSize
    property alias pinnedApps: adapter.pinnedApps
    property alias desktopWidgets: adapter.desktopWidgets

    // Motion
    property alias animationSpeed: adapter.animationSpeed
    property alias reduceMotion: adapter.reduceMotion

    // Notifications & lock
    property alias dnd: adapter.dnd
    property alias popupTimeout: adapter.popupTimeout
    property alias lockShowMedia: adapter.lockShowMedia
    property alias lockShowNotifications: adapter.lockShowNotifications

    // First run
    property alias welcomeDone: adapter.welcomeDone

    function set(key, value) {
        adapter[key] = value;
    }

    Component.onCompleted: Quickshell.execDetached(["mkdir", "-p", root.dir, root.cacheDir])

    FileView {
        id: file

        path: root.dir + "/config.json"
        watchChanges: true
        blockLoading: true
        onFileChanged: reload()
        onAdapterUpdated: writeAdapter()
        onLoaded: root.loaded = true
        onLoadFailed: error => {
            if (error === FileViewError.FileNotFound)
                writeAdapter();
            root.loaded = true;
        }

        JsonAdapter {
            id: adapter

            property string style: "expressive"
            // "0".."3" selects a curated palette, "dynamic" follows the wallpaper (matugen).
            property string palette: "0"
            property string wallpaper: ""
            // "decor" draws the style's own generative wallpaper, "image" uses `wallpaper`.
            property string wallpaperMode: "decor"
            property string wallpaperDir: root.home + "/Pictures/Wallpapers"

            // "auto" lets the style decide; otherwise "top" | "bottom" | "left".
            property string barPosition: "auto"
            property int workspaceCount: 5
            property bool showSeconds: false
            property bool clock24h: true
            property bool dockEnabled: true
            property int dockIconSize: 52
            property list<string> pinnedApps: ["org.wezfurlong.wezterm", "org.gnome.Nautilus", "firefox", "org.gnome.Rhythmbox3", "thunderbird", "org.gnome.Settings"]
            property bool desktopWidgets: true

            property real animationSpeed: 1.0
            property bool reduceMotion: false

            property bool dnd: false
            property int popupTimeout: 6
            property bool lockShowMedia: true
            property bool lockShowNotifications: true

            // Flipped once the welcome wizard is finished or skipped.
            property bool welcomeDone: false
        }
    }
}
