import QtQuick
import qs.theme.base
import "../base/Palette.js" as P

// Píxel: 8-bit. Square everything, 4px ink borders, stepped motion snapped to a
// 4px grid so animations look frame-by-frame.
StyleBase {
    key: "pixel"
    name: "Píxel"
    tagline: "8 bits, bordes gruesos y movimiento por cuadros"

    palettes: [
        P.make({ name: "Noche", dark: false, bg: "#1D2B53", onBg: "#FFF1E8", onBgMuted: "#C2C3C7", surface: "#FFF1E8", surfaceHigh: "#FFFFFF",
                 surfaceLow: "#C2C3C7", outline: "#000000", text: "#000000", textMuted: "#3A3A50", accent: "#D6003C", onAccent: "#FFFFFF",
                 accentSoft: "#29ADFF", onAccentSoft: "#000000", accent2: "#FFEC27", danger: "#D6003C", shadow: "#000000",
                 decor: ["#FFF1E8", "#FFEC27", "#008751", "#00A65E"] }),
        P.make({ name: "Día", dark: false, bg: "#29ADFF", onBg: "#000000", onBgMuted: "#1D2B53", surface: "#FFF1E8", surfaceHigh: "#FFFFFF",
                 surfaceLow: "#C2C3C7", outline: "#000000", text: "#000000", textMuted: "#3A3A50", accent: "#008751", onAccent: "#FFFFFF",
                 accentSoft: "#FFEC27", onAccentSoft: "#000000", accent2: "#FF77A8", danger: "#D6003C", shadow: "#000000",
                 decor: ["#FFFFFF", "#FFEC27", "#00A65E", "#008751"] }),
        P.make({ name: "Mazmorra", dark: true, bg: "#1A1C2C", onBg: "#F4F4F4", onBgMuted: "#94B0C2", surface: "#333C57", surfaceHigh: "#41496A",
                 surfaceLow: "#262B44", outline: "#000000", text: "#F4F4F4", textMuted: "#94B0C2", accent: "#B13E53", onAccent: "#F4F4F4",
                 accentSoft: "#257179", onAccentSoft: "#F4F4F4", accent2: "#FFCD75", danger: "#B13E53", shadow: "#000000",
                 decor: ["#F4F4F4", "#FFCD75", "#38B764", "#257179"] }),
        P.make({ name: "Portátil", dark: false, bg: "#0F380F", onBg: "#9BBC0F", onBgMuted: "#8BAC0F", surface: "#9BBC0F", surfaceHigh: "#8BAC0F",
                 surfaceLow: "#306230", outline: "#0F380F", text: "#0F380F", textMuted: "#306230", accent: "#0F380F", onAccent: "#9BBC0F",
                 accentSoft: "#306230", onAccentSoft: "#9BBC0F", accent2: "#306230", danger: "#0F380F", onDanger: "#9BBC0F", shadow: "#0F380F",
                 decor: ["#9BBC0F", "#8BAC0F", "#306230", "#306230"] })
    ]

    dynamicDark: false
    fromMaterial: (m, base) => P.make({
        name: "Dinámica", dark: false, bg: m.on_primary_fixed, onBg: m.primary_fixed, onBgMuted: m.primary_fixed_dim,
        surface: m.surface_container_lowest, surfaceHigh: "#FFFFFF", surfaceLow: m.surface_container_highest, outline: "#000000",
        text: "#000000", textMuted: m.on_surface_variant, accent: m.primary, onAccent: m.on_primary, accentSoft: m.tertiary_fixed_dim,
        onAccentSoft: "#000000", accent2: m.secondary_fixed, shadow: "#000000",
        decor: [m.primary_fixed, m.tertiary_fixed, m.secondary, m.primary]
    })

    fontDisplay: Fonts.pressStart
    fontBody: Fonts.pixelify
    fontMono: Fonts.pixelify
    displayWeight: Font.Normal
    bodyWeight: Font.Medium
    displayScale: 0.55
    bodyScale: 1.05

    radius: 0
    radiusControl: 0
    radiusChip: 0
    borderWidth: 4
    shadow: "hard"
    shadowOffset: 6

    barPosition: "top"
    barMode: "full"
    barSize: 56
    controlCenter: "center"
    launcher: "grid"
    lock: "split"
    clock: "pixel"
    clockAlign: "center"

    toggle: "square"
    slider: "ticks"
    progress: "ticks"

    durFast: 120
    durNormal: 240
    durSlow: 400
    easing: Easing.Linear
    enter: "drop"
    snap: 4
}
