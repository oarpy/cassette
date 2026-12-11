import QtQuick
import qs.theme.base
import "../base/Palette.js" as P

// Terminal: phosphor CRT. Monospace everything, scanlines, typewriter reveals
// and instant, linear motion.
StyleBase {
    key: "terminal"
    name: "Terminal"
    tagline: "Fósforo en un CRT, todo con teclado"

    palettes: [
        P.make({ name: "Fósforo", bg: "#050A06", surface: "#07140B", surfaceHigh: "#0B1F11", surfaceLow: "#06100A", outline: "#2A7A44",
                 text: "#9DFFB4", textMuted: "#5CC877", accent: "#7CFF9B", onAccent: "#021006", accentSoft: "#123A1E", onAccentSoft: "#9DFFB4",
                 accent2: "#FFB000", danger: "#FF5F56", onDanger: "#021006", shadow: "#7CFF9B", decor: ["#7CFF9B", "#3FA45A", "#123A1E", "#FFB000"] }),
        P.make({ name: "Ámbar", bg: "#0A0702", surface: "#140E04", surfaceHigh: "#1F1606", surfaceLow: "#0F0A03", outline: "#7A5418",
                 text: "#FFC966", textMuted: "#C8902E", accent: "#FFB000", onAccent: "#140E04", accentSoft: "#3A2A0A", onAccentSoft: "#FFC966",
                 accent2: "#7CFF9B", danger: "#FF5F56", onDanger: "#140E04", shadow: "#FFB000", decor: ["#FFB000", "#B37A12", "#3A2A0A", "#7CFF9B"] }),
        P.make({ name: "Cian", bg: "#03080B", surface: "#06131A", surfaceHigh: "#0A1E28", surfaceLow: "#040D12", outline: "#1E5E78",
                 text: "#9FE8FF", textMuted: "#4FA8C8", accent: "#3DD6FF", onAccent: "#021016", accentSoft: "#0E3646", onAccentSoft: "#9FE8FF",
                 accent2: "#FF5F87", danger: "#FF5F87", onDanger: "#021016", shadow: "#3DD6FF", decor: ["#3DD6FF", "#2A8FB0", "#0E3646", "#FF5F87"] }),
        P.make({ name: "Papel", dark: false, bg: "#F4F1E8", surface: "#FBF9F2", surfaceHigh: "#ECE7DA", surfaceLow: "#F0ECE1", outline: "#8A8370",
                 text: "#2B2A25", textMuted: "#5F5B4E", accent: "#2B2A25", onAccent: "#F4F1E8", accentSoft: "#E2DCCB", onAccentSoft: "#2B2A25",
                 accent2: "#B3261E", danger: "#B3261E", onDanger: "#FFFFFF", shadow: "#2B2A25", decor: ["#2B2A25", "#8A8370", "#E2DCCB", "#B3261E"] })
    ]

    dynamicDark: true
    fromMaterial: (m, base) => P.make({
        name: "Dinámica", bg: P.mix(m.surface_container_lowest, "#000000", 0.6), surface: P.mix(m.surface_container_lowest, "#000000", 0.4),
        surfaceHigh: m.surface_container_low, surfaceLow: P.mix(m.surface_container_lowest, "#000000", 0.5), outline: P.mix(m.primary, "#000000", 0.5),
        text: m.primary_fixed, textMuted: m.primary, accent: m.primary, onAccent: m.on_primary, accentSoft: P.mix(m.primary, "#000000", 0.75),
        onAccentSoft: m.primary_fixed, accent2: m.tertiary, danger: m.error, onDanger: m.on_error, shadow: m.primary,
        decor: [m.primary, m.primary_fixed_dim, P.mix(m.primary, "#000000", 0.75), m.tertiary]
    })

    fontDisplay: Fonts.vt323
    fontBody: Fonts.plexMono
    fontMono: Fonts.plexMono
    displayWeight: Font.Normal
    displayScale: 1.35
    bodyScale: 0.95
    upperLabels: true
    labelSpacing: 2

    radius: 0
    radiusControl: 0
    radiusChip: 0
    borderWidth: 1
    shadow: "glow"
    shadowOffset: 0
    scanlines: true

    barPosition: "top"
    barMode: "full"
    barSize: 40
    controlCenter: "right"
    launcher: "list"
    lock: "center"
    clock: "terminal"

    toggle: "text"
    slider: "ticks"
    progress: "ticks"

    durFast: 70
    durNormal: 140
    durSlow: 260
    easing: Easing.Linear
    enter: "type"
}
