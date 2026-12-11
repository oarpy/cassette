import QtQuick
import qs.theme.base
import "../base/Palette.js" as P

// Bloque: neo-brutalism. Thick ink borders, hard offset shadows that collapse
// when pressed, flat saturated colour.
StyleBase {
    key: "block"
    name: "Bloque"
    tagline: "Papel, tinta y sombras duras"

    palettes: [
        P.make({ name: "Primario", dark: false, bg: "#F3EEE3", surface: "#FFFDF7", surfaceHigh: "#F3EEE3", surfaceLow: "#E4DDCD", outline: "#111111",
                 text: "#111111", textMuted: "#4A4A4A", accent: "#FFD23F", onAccent: "#111111", accentSoft: "#8FB3FF", onAccentSoft: "#111111",
                 accent2: "#FF8FB1", danger: "#FF5A4E", onDanger: "#111111", shadow: "#111111", decor: ["#FFD23F", "#2F4BFF", "#FF8FB1", "#6FDB8C"] }),
        P.make({ name: "Pastel", dark: false, bg: "#F5F0FA", surface: "#FFFFFF", surfaceHigh: "#F5F0FA", surfaceLow: "#E6DFF0", outline: "#1B1630",
                 text: "#1B1630", textMuted: "#4C4566", accent: "#FFE58A", onAccent: "#1B1630", accentSoft: "#BFD4FF", onAccentSoft: "#1B1630",
                 accent2: "#C9A7FF", danger: "#FF8A80", onDanger: "#1B1630", shadow: "#1B1630", decor: ["#FFE58A", "#BFD4FF", "#C9A7FF", "#A8E6C1"] }),
        P.make({ name: "Neón", dark: false, bg: "#F2F2EC", surface: "#FFFFFF", surfaceHigh: "#F2F2EC", surfaceLow: "#E2E2D8", outline: "#0A0A0A",
                 text: "#0A0A0A", textMuted: "#3D3D3D", accent: "#C6FF3D", onAccent: "#0A0A0A", accentSoft: "#7DF9FF", onAccentSoft: "#0A0A0A",
                 accent2: "#FF4FD8", danger: "#FF3B30", onDanger: "#0A0A0A", shadow: "#0A0A0A", decor: ["#C6FF3D", "#7DF9FF", "#FF4FD8", "#FFB800"] }),
        P.make({ name: "Noche", dark: true, bg: "#151515", surface: "#232323", surfaceHigh: "#1B1B1B", surfaceLow: "#2E2E2E", outline: "#F3EEE3",
                 text: "#F3EEE3", textMuted: "#BDB6A8", accent: "#FFD23F", onAccent: "#111111", accentSoft: "#2F4BFF", onAccentSoft: "#FFFFFF",
                 accent2: "#FF8FB1", danger: "#FF5A4E", onDanger: "#111111", shadow: "#F3EEE3", decor: ["#FFD23F", "#2F4BFF", "#FF8FB1", "#6FDB8C"] })
    ]

    dynamicDark: false
    fromMaterial: (m, base) => P.make({
        name: "Dinámica", dark: false, bg: m.surface_container, surface: m.surface_container_lowest, surfaceHigh: m.surface_container,
        surfaceLow: m.surface_container_highest, outline: "#111111", text: "#111111", textMuted: "#4A4A4A",
        accent: m.primary_fixed_dim, onAccent: "#111111", accentSoft: m.secondary_fixed_dim, onAccentSoft: "#111111",
        accent2: m.tertiary_fixed_dim, danger: "#FF5A4E", onDanger: "#111111", shadow: "#111111",
        decor: [m.primary_fixed_dim, m.secondary_fixed_dim, m.tertiary_fixed_dim, m.primary_container]
    })

    fontDisplay: Fonts.archivo
    fontBody: Fonts.archivo
    fontMono: Fonts.plexMono
    displayWeight: Font.Black
    bodyWeight: Font.DemiBold
    displaySpacing: -1
    labelSpacing: 1

    radius: 16
    radiusControl: 10
    radiusChip: 10
    borderWidth: 3
    shadow: "hard"
    shadowOffset: 6

    barPosition: "top"
    barMode: "islands"
    barSize: 52
    controlCenter: "center"
    launcher: "grid"
    lock: "split"
    clock: "blocks"

    toggle: "square"
    slider: "bar"
    progress: "bar"

    durFast: 110
    durNormal: 220
    durSlow: 380
    easing: Easing.OutBack
    overshoot: 0.9
    enter: "press"
}
