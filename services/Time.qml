pragma Singleton

import QtQuick
import Quickshell
import qs.config

// Wall clock, formatted in Spanish. Demo mode freezes the time at 14:32 so
// screenshots are reproducible.
Singleton {
    id: root

    readonly property var locale: Qt.locale("es_ES")
    readonly property date now: Config.demo ? new Date(2026, 11, 11, 14, 32, 7) : clock.date

    readonly property string hours: pad(Config.clock24h ? now.getHours() : (now.getHours() % 12 || 12))
    readonly property string minutes: pad(now.getMinutes())
    readonly property string seconds: pad(now.getSeconds())
    readonly property string time: hours + ":" + minutes + (Config.showSeconds ? ":" + seconds : "")
    readonly property string dateLong: cap(now.toLocaleDateString(locale, "dddd, d 'de' MMMM"))
    readonly property string dateShort: now.toLocaleDateString(locale, "ddd d MMM")
    readonly property string weekday: cap(now.toLocaleDateString(locale, "dddd"))

    function pad(n) {
        return n < 10 ? "0" + n : "" + n;
    }

    function cap(s) {
        return s.length ? s[0].toUpperCase() + s.slice(1) : s;
    }

    SystemClock {
        id: clock

        precision: Config.showSeconds ? SystemClock.Seconds : SystemClock.Minutes
    }
}
