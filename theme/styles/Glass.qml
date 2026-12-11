import QtQuick
import qs.theme.base
import "../base/Palette.js" as P

// Cristal: frosted translucent panels over coloured light. Panels expose the
// layer namespace "cassette-*" so Hyprland/Umbriel can blur what is behind them.
StyleBase {
    key: "glass"
    name: "Cristal"
    tagline: "Paneles esmerilados sobre luz de color"

    palettes: [
        P.make({ name: "Atardecer", bg: "#1B1035", surface: "#80100E20", surfaceHigh: "#24FFFFFF", surfaceLow: "#14FFFFFF", outline: "#38FFFFFF",
                 text: "#FFFFFF", textMuted: "#E6E1F0", accent: "#FFFFFF", onAccent: "#15122A", accentSoft: "#33FFFFFF", onAccentSoft: "#FFFFFF",
                 accent2: "#FFB4A8", shadow: "#000000", decor: ["#FF5A36", "#E8287A", "#6B34E8", "#E0832E"] }),
        P.make({ name: "Océano", bg: "#06152A", surface: "#80081426", surfaceHigh: "#24FFFFFF", surfaceLow: "#14FFFFFF", outline: "#38FFFFFF",
                 text: "#FFFFFF", textMuted: "#DDE8F5", accent: "#FFFFFF", onAccent: "#06152A", accentSoft: "#33FFFFFF", onAccentSoft: "#FFFFFF",
                 accent2: "#7FE7FF", shadow: "#000000", decor: ["#0096D6", "#2D5BFF", "#00A88A", "#6A4FE0"] }),
        P.make({ name: "Aurora", bg: "#071615", surface: "#800A1716", surfaceHigh: "#24FFFFFF", surfaceLow: "#14FFFFFF", outline: "#38FFFFFF",
                 text: "#FFFFFF", textMuted: "#DDF2EC", accent: "#FFFFFF", onAccent: "#071615", accentSoft: "#33FFFFFF", onAccentSoft: "#FFFFFF",
                 accent2: "#B6F3D9", shadow: "#000000", decor: ["#16C98A", "#0083D1", "#9A3DE0", "#0FB5A0"] }),
        P.make({ name: "Niebla", dark: false, bg: "#DCE3F0", surface: "#A6FFFFFF", surfaceHigh: "#80FFFFFF", surfaceLow: "#59FFFFFF", outline: "#80FFFFFF",
                 text: "#1A1F2E", textMuted: "#3E4660", accent: "#1A1F2E", onAccent: "#FFFFFF", accentSoft: "#59FFFFFF", onAccentSoft: "#1A1F2E",
                 accent2: "#7A5CFF", shadow: "#3A4260", decor: ["#9EC5FF", "#FFC6D9", "#C8B6FF", "#B8F0E0"] })
    ]

    dynamicDark: true
    fromMaterial: (m, base) => P.make({
        name: "Dinámica", bg: m.surface_dim, surface: P.alpha(m.surface_container_lowest, 0.55), surfaceHigh: "#24FFFFFF",
        surfaceLow: "#14FFFFFF", outline: "#38FFFFFF", text: "#FFFFFF", textMuted: m.on_surface_variant,
        accent: "#FFFFFF", onAccent: m.surface_container_lowest, accentSoft: "#33FFFFFF", onAccentSoft: "#FFFFFF",
        accent2: m.tertiary, decor: [m.primary, m.tertiary, m.secondary, m.primary_container]
    })

    fontDisplay: Fonts.jakarta
    fontBody: Fonts.jakarta
    fontMono: Fonts.plexMono
    displayWeight: Font.Light
    bodyWeight: Font.Medium

    radius: 30
    radiusControl: 22
    borderWidth: 1
    shadow: "soft"
    shadowOffset: 18
    glass: true

    barPosition: "top"
    barMode: "full"
    barSize: 48
    controlCenter: "right"
    launcher: "grid"
    lock: "center"
    clock: "thin"
    clockAlign: "center"

    toggle: "pill"
    slider: "thick"
    progress: "bar"

    durFast: 180
    durNormal: 360
    durSlow: 560
    easing: Easing.OutQuart
    enter: "blur"
}
