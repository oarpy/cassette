import QtQuick
import qs.theme.base
import "../base/Palette.js" as P

// Arcilla: soft neumorphism. No borders, light from the top-left, controls that
// sink into the surface when pressed. Slow, cushioned motion.
StyleBase {
    key: "clay"
    name: "Arcilla"
    tagline: "Relieve suave, sin bordes, todo acolchado"

    palettes: [
        P.make({ name: "Niebla", dark: false, bg: "#E6E9EF", surface: "#E6E9EF", surfaceHigh: "#E6E9EF", surfaceLow: "#DCE0E7", outline: "#CDD2DC",
                 text: "#2F3646", textMuted: "#5C6478", accent: "#5B6BE8", onAccent: "#FFFFFF", accentSoft: "#D5DAFB", onAccentSoft: "#2F3646",
                 accent2: "#F28FAD", shadow: "#B9BFCC", shadowLight: "#FFFFFF", decor: ["#E6E9EF", "#5B6BE8", "#F28FAD", "#DCE0E7"] }),
        P.make({ name: "Durazno", dark: false, bg: "#F2E6DF", surface: "#F2E6DF", surfaceHigh: "#F2E6DF", surfaceLow: "#E9DAD1", outline: "#E0CFC5",
                 text: "#3D2F29", textMuted: "#7A6358", accent: "#D9694C", onAccent: "#FFFFFF", accentSoft: "#F7D3C6", onAccentSoft: "#3D2F29",
                 accent2: "#6FA38B", shadow: "#D3BFB3", shadowLight: "#FFFFFF", decor: ["#F2E6DF", "#D9694C", "#6FA38B", "#E9DAD1"] }),
        P.make({ name: "Salvia", dark: false, bg: "#E3EBE4", surface: "#E3EBE4", surfaceHigh: "#E3EBE4", surfaceLow: "#D8E2D9", outline: "#CCD8CE",
                 text: "#263529", textMuted: "#57705C", accent: "#3E8E5E", onAccent: "#FFFFFF", accentSoft: "#C9E3D1", onAccentSoft: "#263529",
                 accent2: "#D98E4C", shadow: "#BFCDC2", shadowLight: "#FFFFFF", decor: ["#E3EBE4", "#3E8E5E", "#D98E4C", "#D8E2D9"] }),
        P.make({ name: "Grafito", dark: true, bg: "#2B2F36", surface: "#2B2F36", surfaceHigh: "#2B2F36", surfaceLow: "#262A30", outline: "#3A3F48",
                 text: "#E7EAF0", textMuted: "#A7AFBF", accent: "#8C9BFF", onAccent: "#10131A", accentSoft: "#3B4260", onAccentSoft: "#E7EAF0",
                 accent2: "#FF9FBF", shadow: "#1C1F24", shadowLight: "#3A3F48", decor: ["#2B2F36", "#8C9BFF", "#FF9FBF", "#262A30"] })
    ]

    dynamicDark: false
    fromMaterial: (m, base) => P.make({
        name: "Dinámica", dark: false, bg: m.surface_container, surface: m.surface_container, surfaceHigh: m.surface_container,
        surfaceLow: m.surface_container_high, outline: m.outline_variant, text: m.on_surface, textMuted: m.on_surface_variant,
        accent: m.primary, onAccent: m.on_primary, accentSoft: m.primary_container, onAccentSoft: m.on_primary_container,
        accent2: m.tertiary, shadow: P.mix(m.surface_container, "#000000", 0.18), shadowLight: P.mix(m.surface_container, "#FFFFFF", 0.7),
        decor: [m.surface_container, m.primary, m.tertiary, m.surface_container_high]
    })

    fontDisplay: Fonts.manrope
    fontBody: Fonts.manrope
    fontMono: Fonts.plexMono
    displayWeight: Font.ExtraBold
    bodyWeight: Font.DemiBold
    displaySpacing: -4

    radius: 34
    radiusControl: 20
    shadow: "neumorph"
    shadowOffset: 10

    barPosition: "bottom"
    barMode: "islands"
    barSize: 56
    controlCenter: "right"
    launcher: "grid"
    lock: "center"
    clock: "big"
    dock: false

    toggle: "pill"
    slider: "bar"
    progress: "bar"

    durFast: 220
    durNormal: 460
    durSlow: 720
    easing: Easing.OutQuint
    enter: "fade"
}
