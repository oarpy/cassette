pragma Singleton

import QtQuick
import Quickshell
import qs.config
import qs.theme.base
import qs.theme.styles

// Resolves the active style + palette into animated design tokens.
//
// Everything visual binds to these tokens, never to a style directly, so a
// palette or style switch cross-fades colours and morphs geometry across the
// whole shell at once.
Singleton {
    id: root

    // ----- registry ---------------------------------------------------------
    readonly property var styles: [expressive, pill, glass, block, terminal, y2k, pixel, clay]
    readonly property StyleBase style: styles.find(s => s.key === Config.style) ?? expressive

    function styleByKey(key) {
        return styles.find(s => s.key === key) ?? expressive;
    }

    function cycleStyle(step) {
        const i = styles.indexOf(style);
        Config.style = styles[(i + step + styles.length) % styles.length].key;
    }

    function cyclePalette(step) {
        const order = ["0", "1", "2", "3"].concat(Matugen.ready ? ["dynamic"] : []);
        const i = Math.max(0, order.indexOf(Config.palette));
        Config.palette = order[(i + step + order.length) % order.length];
    }

    Expressive { id: expressive }
    Pill { id: pill }
    Glass { id: glass }
    Block { id: block }
    Terminal { id: terminal }
    Y2k { id: y2k }
    Pixel { id: pixel }
    Clay { id: clay }

    // ----- palette ------------------------------------------------------------
    readonly property bool dynamic: Config.palette === "dynamic"
    readonly property int paletteIndex: Math.max(0, Math.min(3, parseInt(Config.palette) || 0))
    readonly property var palette: (dynamic && Matugen.ready)
        ? style.fromMaterial(style.dynamicDark ? Matugen.dark : Matugen.light, style.palettes[0])
        : style.palettes[paletteIndex]
    readonly property bool dark: palette.dark

    // Every palette the active style offers, ready for pickers: the four
    // curated ones plus the matugen one (pal is null until it is generated).
    readonly property var paletteChoices: style.palettes.map((p, i) => ({ id: String(i), pal: p, name: p.name }))
        .concat([{ id: "dynamic", name: "Dinámica", pal: Matugen.ready ? style.fromMaterial(style.dynamicDark ? Matugen.dark : Matugen.light, style.palettes[0]) : null }])

    // ----- animated tokens ---------------------------------------------------------
    // Every palette/style switch snapshots the tokens currently on screen and
    // tweens them towards the new target with a single animation, so the whole
    // shell cross-fades colours and morphs geometry in sync.
    // (Behavior + ColorAnimation inside a Quickshell Singleton is unreliable,
    // hence the explicit tween.)
    readonly property var colorKeys: ["bg", "bgFg", "bgFgMuted", "surface", "surfaceHigh", "surfaceLow", "outline", "text", "textMuted",
        "accent", "accentFg", "accentSoft", "accentSoftFg", "accent2", "danger", "dangerFg", "shadow", "shadowLight", "decor0", "decor1", "decor2", "decor3"]
    readonly property var numberKeys: ["radius", "radiusControl", "radiusChip", "borderWidth", "shadowOffset"]

    readonly property var target: Object.assign({}, palette, {
        bgFg: palette.onBg, bgFgMuted: palette.onBgMuted, accentFg: palette.onAccent, accentSoftFg: palette.onAccentSoft, dangerFg: palette.onDanger,
        decor0: palette.decor[0], decor1: palette.decor[1], decor2: palette.decor[2], decor3: palette.decor[3],
        radius: style.radius, radiusControl: style.radiusControl, radiusChip: Math.min(style.radiusChip, 999),
        borderWidth: style.borderWidth, shadowOffset: style.shadowOffset
    })
    property var from: target
    property real tween: 1

    onTargetChanged: {
        const snap = {};
        for (const k of colorKeys)
            snap[k] = root[k];
        for (const k of numberKeys)
            snap[k] = root[k];
        from = snap;
        tween = 0;
        tweenAnim.restart();
    }

    NumberAnimation {
        id: tweenAnim

        target: root
        property: "tween"
        from: 0
        to: 1
        duration: Config.reduceMotion ? 0 : 600
        easing.type: Easing.InOutCubic
    }

    // Both guard against a missing target value, which only happens while the
    // engine tears the singletons down (e.g. the greeter quitting after launch).
    function lerpColor(k) {
        if (target[k] === undefined)
            return "transparent";
        const a = Qt.color(from[k] ?? target[k]), b = Qt.color(target[k]), t = tween;
        if (t >= 1)
            return b;
        return Qt.rgba(a.r + (b.r - a.r) * t, a.g + (b.g - a.g) * t, a.b + (b.b - a.b) * t, a.a + (b.a - a.a) * t);
    }

    function lerp(k) {
        if (target[k] === undefined)
            return 0;
        const a = from[k] ?? target[k], b = target[k];
        return a + (b - a) * tween;
    }

    readonly property color bg: lerpColor("bg")
    readonly property color bgFg: lerpColor("bgFg")
    readonly property color bgFgMuted: lerpColor("bgFgMuted")
    readonly property color surface: lerpColor("surface")
    readonly property color surfaceHigh: lerpColor("surfaceHigh")
    readonly property color surfaceLow: lerpColor("surfaceLow")
    readonly property color outline: lerpColor("outline")
    readonly property color text: lerpColor("text")
    readonly property color textMuted: lerpColor("textMuted")
    readonly property color accent: lerpColor("accent")
    readonly property color accentFg: lerpColor("accentFg")
    readonly property color accentSoft: lerpColor("accentSoft")
    readonly property color accentSoftFg: lerpColor("accentSoftFg")
    readonly property color accent2: lerpColor("accent2")
    readonly property color danger: lerpColor("danger")
    readonly property color dangerFg: lerpColor("dangerFg")
    readonly property color shadow: lerpColor("shadow")
    readonly property color shadowLight: lerpColor("shadowLight")
    readonly property color decor0: lerpColor("decor0")
    readonly property color decor1: lerpColor("decor1")
    readonly property color decor2: lerpColor("decor2")
    readonly property color decor3: lerpColor("decor3")

    // Accent used as text (eyebrows, section titles). Some palettes pick an
    // accent meant for fills (Bloque's yellow on cream); below 3:1 against the
    // surface it falls back to the text colour. Decided on the target palette
    // so it does not flicker mid-crossfade.
    readonly property bool accentReadable: contrast(Qt.color(target.accent), Qt.color(target.surface)) >= 3
    readonly property color accentText: accentReadable ? accent : text

    function luminance(c) {
        const f = v => v <= 0.03928 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4);
        return 0.2126 * f(c.r) + 0.7152 * f(c.g) + 0.0722 * f(c.b);
    }
    function contrast(a, b) {
        const x = luminance(a), y = luminance(b);
        return (Math.max(x, y) + 0.05) / (Math.min(x, y) + 0.05);
    }

    // ----- typography -----------------------------------------------------------
    readonly property string fontDisplay: style.fontDisplay
    readonly property string fontBody: style.fontBody
    readonly property string fontMono: style.fontMono
    readonly property int displayWeight: style.displayWeight
    readonly property int bodyWeight: style.bodyWeight

    function fontSize(role) {
        const d = style.displayScale, b = style.bodyScale;
        switch (role) {
        case "hero": return Math.round(168 * d);
        case "display": return Math.round(56 * d);
        case "headline": return Math.round(30 * d);
        case "title": return Math.round(17 * b);
        case "body": return Math.round(14 * b);
        case "label": return Math.round(12 * b);
        case "caption": return Math.round(11 * b);
        default: return Math.round(14 * b);
        }
    }

    // ----- geometry ------------------------------------------------------------------
    readonly property real radius: lerp("radius")
    readonly property real radiusControl: lerp("radiusControl")
    readonly property real radiusChip: lerp("radiusChip")
    readonly property real borderWidth: lerp("borderWidth")
    readonly property real shadowOffset: lerp("shadowOffset")
    readonly property real spacing: style.spacing
    readonly property real padding: style.padding


    // ----- layout -------------------------------------------------------------------
    readonly property string barPosition: Config.barPosition === "auto" ? style.barPosition : Config.barPosition
    readonly property bool barVertical: barPosition === "left"
    readonly property int barSize: style.barSize
    readonly property bool dockVisible: Config.dockEnabled && style.dock && barPosition !== "bottom"

    // ----- motion -------------------------------------------------------------------
    readonly property real speed: Config.reduceMotion ? 0 : 1 / Math.max(0.25, Config.animationSpeed)
    readonly property int fast: Math.round(style.durFast * speed)
    readonly property int normal: Math.round(style.durNormal * speed)
    readonly property int slow: Math.round(style.durSlow * speed)
    readonly property int easing: style.easing
    readonly property real overshoot: style.overshoot
    readonly property string enter: style.enter
    readonly property int snap: style.snap

    // Snap a coordinate to the style grid (Píxel moves in 4px steps).
    function px(v) {
        return snap > 0 ? Math.round(v / snap) * snap : v;
    }

    function alpha(c, a) {
        return Qt.rgba(c.r, c.g, c.b, a);
    }
}
