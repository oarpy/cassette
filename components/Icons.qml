pragma Singleton

import QtQuick
import Quickshell

// Stroke icon set drawn on a 24×24 grid. Paths are plain SVG so any icon can be
// added without shipping an icon font.
Singleton {
    readonly property var paths: ({
        grid: "M4 4h6v6H4zM14 4h6v6h-6zM4 14h6v6H4zM14 14h6v6h-6z",
        apps: "M7 4.5a2.5 2.5 0 1 0 0 5 2.5 2.5 0 0 0 0-5zM17 4.5a2.5 2.5 0 1 0 0 5 2.5 2.5 0 0 0 0-5zM7 14.5a2.5 2.5 0 1 0 0 5 2.5 2.5 0 0 0 0-5zM17 14.5a2.5 2.5 0 1 0 0 5 2.5 2.5 0 0 0 0-5z",
        search: "M11 4a7 7 0 1 0 0 14 7 7 0 0 0 0-14zM20 20l-4-4",
        wifi: "M2 8.5a15 15 0 0 1 20 0M5.5 12a10 10 0 0 1 13 0M9 15.5a5 5 0 0 1 6 0M12 19h.01",
        wifiOff: "M3 3l18 18M9 15.5a5 5 0 0 1 6 0M12 19h.01M5.5 12a10 10 0 0 1 4-2.4M2 8.5a15 15 0 0 1 4.7-3",
        bluetooth: "M7 7l10 10-5 4V3l5 4L7 17",
        vpn: "M12 3l7 3v5c0 5-3 8-7 10-4-2-7-5-7-10V6z",
        dnd: "M12 3a9 9 0 1 0 0 18 9 9 0 0 0 0-18zM8 12h8",
        moon: "M20 14.5A8 8 0 0 1 9.5 4a8 8 0 1 0 10.5 10.5z",
        coffee: "M4 9h12v5a5 5 0 0 1-5 5H9a5 5 0 0 1-5-5zM16 10h2a2 2 0 0 1 0 4h-2M8 3v3M12 3v3",
        mic: "M9 6a3 3 0 0 1 6 0v5a3 3 0 0 1-6 0zM5 11a7 7 0 0 0 14 0M12 18v3",
        volume: "M4 9h4l5-4v14l-5-4H4zM17 9a4 4 0 0 1 0 6M19.5 6.5a8 8 0 0 1 0 11",
        volumeMute: "M4 9h4l5-4v14l-5-4H4zM17 9l5 6M22 9l-5 6",
        sun: "M12 8a4 4 0 1 0 0 8 4 4 0 0 0 0-8zM12 2v2M12 20v2M2 12h2M20 12h2M5 5l1.5 1.5M17.5 17.5L19 19M5 19l1.5-1.5M17.5 6.5L19 5",
        power: "M12 3v8M6.5 6.5a8 8 0 1 0 11 0",
        settings: "M4 7h10M18 7h2M4 17h4M12 17h8M16 5v4M10 15v4",
        lock: "M6 11h12v9H6zM8 11V8a4 4 0 0 1 8 0v3",
        restart: "M21 12a9 9 0 1 1-3-6.7M21 4v5h-5",
        sleep: "M20 14.5A8 8 0 0 1 9.5 4a8 8 0 1 0 10.5 10.5z",
        logout: "M15 4h4v16h-4M10 8l-4 4 4 4M6 12h10",
        play: "M7 4.5v15l12-7.5z",
        pause: "M7 5h3.5v14H7zM13.5 5H17v14h-3.5z",
        prev: "M6 5h2v14H6zM20 5v14L9 12z",
        next: "M16 5h2v14h-2zM4 5v14l11-7z",
        bell: "M6 16v-5a6 6 0 0 1 12 0v5l2 2H4zM10 21h4",
        calendar: "M4 5h16v15H4zM4 10h16M9 3v4M15 3v4",
        cloud: "M7 18h10a4 4 0 0 0 0-8 6 6 0 0 0-11.5 1.5A3.3 3.3 0 0 0 7 18z",
        download: "M12 4v11M7 10l5 5 5-5M5 20h14",
        chat: "M4 5h16v11H9l-5 4z",
        close: "M6 6l12 12M18 6L6 18",
        check: "M5 12l5 5 9-10",
        chevronDown: "M7 10l5 5 5-5",
        chevronRight: "M9 6l6 6-6 6",
        chevronLeft: "M15 6l-6 6 6 6",
        arrowRight: "M5 12h14M13 6l6 6-6 6",
        user: "M12 4a4 4 0 1 0 0 8 4 4 0 0 0 0-8zM4 21a8 8 0 0 1 16 0",
        terminal: "M5 7l5 5-5 5M12 17h7",
        folder: "M3 7a2 2 0 0 1 2-2h4l2 2h8a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z",
        globe: "M12 3a9 9 0 1 0 0 18 9 9 0 0 0 0-18zM3 12h18M12 3c3 3 3 15 0 18M12 3c-3 3-3 15 0 18",
        music: "M9 18V5l11-2v13M9 18a3 3 0 1 1-6 0 3 3 0 0 1 6 0zM20 16a3 3 0 1 1-6 0 3 3 0 0 1 6 0z",
        mail: "M3 5h18v14H3zM4 7l8 6 8-6",
        note: "M6 3h9l4 4v14H6zM9 12h6M9 16h6",
        image: "M4 5h16v14H4zM4 16l5-5 4 4 3-3 4 4M15 9h.01",
        pin: "M9 4h6l-1 6 4 3H6l4-3zM12 13v8",
        trash: "M4 7h16M10 11v6M14 11v6M6 7l1 13h10l1-13M9 7V4h6v3",
        palette: "M12 3a9 9 0 1 0 0 18c1.5 0 2-1 2-2s-1-1.5-1-2.5 1-1.5 2-1.5h2a4 4 0 0 0 4-4c0-4.5-4-8-9-8zM7.5 11.5h.01M10 7.5h.01M15 7.5h.01",
        layers: "M12 3l9 5-9 5-9-5zM3 13l9 5 9-5",
        sparkles: "M12 3l1.8 5.2L19 10l-5.2 1.8L12 17l-1.8-5.2L5 10l5.2-1.8zM19 16l.8 2.2L22 19l-2.2.8L19 22l-.8-2.2L16 19l2.2-.8z",
        keyboard: "M3 6h18v12H3zM7 10h.01M11 10h.01M15 10h.01M7 14h10",
        monitor: "M3 4h18v12H3zM8 20h8M12 16v4",
        info: "M12 3a9 9 0 1 0 0 18 9 9 0 0 0 0-18zM12 11v6M12 7.5h.01",
        dock: "M3 15h18v5H3zM8 4h8v7H8z",
        bar: "M3 5h18v4H3zM3 13h18M3 18h12",
        motion: "M4 12c3-6 5-6 8 0s5 6 8 0",
        plus: "M12 5v14M5 12h14",
        battery: "M3 7h15v10H3zM21 10v4",
        clipboard: "M8 4h8v3H8zM6 5H5v16h14V5h-1M9 12h6M9 16h4"
    })

    // Glyphs that read better as solid shapes.
    readonly property var solid: ["play", "pause", "prev", "next"]

    function path(name) {
        return paths[name] ?? paths.info;
    }
}
