import QtQuick
import qs.theme.base
import "../base/Palette.js" as P

// Y2K Cromo: brushed chrome, glossy highlights, bubbles and a shine sweep.
StyleBase {
    key: "y2k"
    name: "Y2K Cromo"
    tagline: "Plata, burbujas y brillo de fin de milenio"

    palettes: [
        P.make({ name: "Cromo azul", dark: false, bg: "#BCD6FF", surface: "#EEF2F8", surfaceHigh: "#E2E9F4", surfaceLow: "#D3DCEA", outline: "#8EA0B8",
                 text: "#13254A", textMuted: "#3D5683", accent: "#1D6CF2", onAccent: "#FFFFFF", accentSoft: "#BFD6FF", onAccentSoft: "#0B2E6B",
                 accent2: "#FF4FB8", shadow: "#1E3C78", decor: ["#A9CBFF", "#F4F8FF", "#FF4FB8", "#9CC8FF"] }),
        P.make({ name: "Chicle", dark: false, bg: "#FFD6EE", surface: "#FFF3FA", surfaceHigh: "#FBE4F1", surfaceLow: "#F3D2E5", outline: "#C58DB0",
                 text: "#4A1336", textMuted: "#7D3D66", accent: "#E8369F", onAccent: "#FFFFFF", accentSoft: "#FFC2E6", onAccentSoft: "#4A1336",
                 accent2: "#1D6CF2", shadow: "#7A1E58", decor: ["#FFB3DD", "#FFF3FA", "#7FB2FF", "#FF7AC8"] }),
        P.make({ name: "Lima ácida", dark: false, bg: "#DDF7C2", surface: "#F6FFF0", surfaceHigh: "#E9F7DC", surfaceLow: "#D6ECC2", outline: "#93B377",
                 text: "#1F3410", textMuted: "#4B6736", accent: "#3F8A00", onAccent: "#FFFFFF", accentSoft: "#C9F29B", onAccentSoft: "#1F3410",
                 accent2: "#00A3E0", shadow: "#2E4E15", decor: ["#C6F57E", "#F6FFF0", "#7AD8FF", "#A6E85C"] }),
        P.make({ name: "Medianoche", dark: true, bg: "#0D1530", surface: "#1B2747", surfaceHigh: "#243257", surfaceLow: "#16203D", outline: "#5A6E99",
                 text: "#E6EEFF", textMuted: "#A9B8DA", accent: "#59A2FF", onAccent: "#071331", accentSoft: "#21417A", onAccentSoft: "#D6E6FF",
                 accent2: "#FF6EC7", shadow: "#000000", decor: ["#1E3A7A", "#3F64B8", "#FF6EC7", "#59A2FF"] })
    ]

    dynamicDark: false
    fromMaterial: (m, base) => P.make({
        name: "Dinámica", dark: false, bg: m.primary_fixed_dim, surface: m.surface_container_lowest, surfaceHigh: m.surface_container_low,
        surfaceLow: m.surface_container_high, outline: m.outline, text: m.on_surface, textMuted: m.on_surface_variant,
        accent: m.primary, onAccent: m.on_primary, accentSoft: m.primary_container, onAccentSoft: m.on_primary_container,
        accent2: m.tertiary, shadow: m.primary, decor: [m.primary_fixed_dim, m.surface_container_lowest, m.tertiary_fixed_dim, m.primary_fixed]
    })

    fontDisplay: Fonts.michroma
    fontBody: Fonts.exo2
    fontMono: Fonts.exo2
    displayWeight: Font.Normal
    bodyWeight: Font.DemiBold
    displayScale: 0.72
    upperLabels: true
    labelSpacing: 2

    radius: 22
    radiusControl: 14
    borderWidth: 1
    shadow: "soft"
    shadowOffset: 12
    gloss: true

    barPosition: "bottom"
    barMode: "full"
    barSize: 56
    controlCenter: "bottom"
    launcher: "grid"
    lock: "center"
    clock: "big"
    clockAlign: "center"
    dock: false

    toggle: "pill"
    slider: "bar"
    progress: "bar"

    durFast: 180
    durNormal: 360
    durSlow: 620
    easing: Easing.OutElastic
    overshoot: 1.0
    enter: "shine"
}
