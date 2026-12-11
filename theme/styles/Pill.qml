import QtQuick
import qs.theme.base
import "../base/Palette.js" as P

// Pill: every container is a capsule, often split in two tones like a pill.
StyleBase {
    key: "pill"
    name: "Pill"
    tagline: "Todo es una cápsula, colores caramelo y rebote elástico"

    palettes: [
        P.make({ name: "Coral", dark: false, bg: "#F3F0FA", surface: "#FFFFFF", surfaceHigh: "#F3F0FA", surfaceLow: "#ECE7F6", outline: "#E4DFEF",
                 text: "#2B2340", textMuted: "#5E5675", accent: "#FF6B6B", onAccent: "#2B2340", accentSoft: "#FFD6D6", onAccentSoft: "#2B2340",
                 accent2: "#FFD166", shadow: "#2B2340", decor: ["#FF6B6B", "#FFD166", "#3CCB9A", "#A78BFA"] }),
        P.make({ name: "Lila", dark: false, bg: "#F1EEFB", surface: "#FFFFFF", surfaceHigh: "#F1EEFB", surfaceLow: "#E9E3F8", outline: "#E1DAF2",
                 text: "#2B2340", textMuted: "#5E5675", accent: "#A78BFA", onAccent: "#2B2340", accentSoft: "#E4DCF7", onAccentSoft: "#2B2340",
                 accent2: "#5AB8FF", shadow: "#2B2340", decor: ["#A78BFA", "#5AB8FF", "#FFB3B3", "#FFD166"] }),
        P.make({ name: "Menta", dark: false, bg: "#EEF7F3", surface: "#FFFFFF", surfaceHigh: "#EEF7F3", surfaceLow: "#E2F1EA", outline: "#D6EAE1",
                 text: "#1F3329", textMuted: "#4E6A5C", accent: "#3CCB9A", onAccent: "#1F3329", accentSoft: "#C7F2E2", onAccentSoft: "#1F3329",
                 accent2: "#FF6B6B", shadow: "#1F3329", decor: ["#3CCB9A", "#FF6B6B", "#FFD166", "#5AB8FF"] }),
        P.make({ name: "Noche", dark: true, bg: "#1E1A2E", surface: "#2B2540", surfaceHigh: "#363050", surfaceLow: "#241F37", outline: "#463F63",
                 text: "#F3F0FA", textMuted: "#C7C0DB", accent: "#FF8A8A", onAccent: "#1E1A2E", accentSoft: "#4A2F45", onAccentSoft: "#FFD6D6",
                 accent2: "#FFD166", shadow: "#000000", decor: ["#FF8A8A", "#FFD166", "#3CCB9A", "#A78BFA"] })
    ]

    dynamicDark: false
    fromMaterial: (m, base) => P.make({
        name: "Dinámica", dark: false, bg: m.surface_container_low, surface: m.surface_container_lowest, surfaceHigh: m.surface_container,
        surfaceLow: m.surface_container_high, outline: m.outline_variant, text: m.on_surface, textMuted: m.on_surface_variant,
        accent: m.primary_fixed_dim, onAccent: m.on_primary_fixed, accentSoft: m.primary_container, onAccentSoft: m.on_primary_container,
        accent2: m.tertiary_fixed_dim, shadow: m.shadow,
        decor: [m.primary_fixed_dim, m.tertiary_fixed_dim, m.secondary_fixed_dim, m.primary_container]
    })

    fontDisplay: Fonts.fredoka
    fontBody: Fonts.nunito
    fontMono: Fonts.nunito
    displayWeight: Font.DemiBold
    bodyWeight: Font.Bold

    radius: 44
    radiusControl: 999
    shadow: "soft"
    shadowOffset: 10

    barPosition: "top"
    barMode: "islands"
    barSize: 48
    controlCenter: "right"
    launcher: "grid"
    lock: "center"
    clock: "capsule"

    toggle: "capsule"
    slider: "capsule"
    progress: "bar"

    durFast: 200
    durNormal: 420
    durSlow: 640
    easing: Easing.OutBack
    overshoot: 1.8
    enter: "pop"
}
