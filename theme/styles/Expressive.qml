import QtQuick
import qs.theme.base
import "../base/Palette.js" as P

// Material 3 Expressive: tonal surfaces, morphing shapes, emphasized type and
// spring-like spatial motion.
StyleBase {
    key: "expressive"
    name: "Material 3 Expressive"
    tagline: "Formas que cambian con el estado y movimiento con resortes"

    palettes: [
        P.make({ name: "Verde", bg: "#111412", surface: "#1D201E", surfaceHigh: "#272A28", surfaceLow: "#181B19", outline: "#424942",
                 text: "#E2E3DF", textMuted: "#C3C8C1", accent: "#A1D39A", onAccent: "#0A390F", accentSoft: "#235024", onAccentSoft: "#BCF0B4",
                 accent2: "#FFB1C8", danger: "#FFB4AB", onDanger: "#690005", decor: ["#1E3B22", "#27482C", "#1A3236", "#FFB1C8"] }),
        P.make({ name: "Lavanda", bg: "#131218", surface: "#1E1D23", surfaceHigh: "#29272E", surfaceLow: "#19181D", outline: "#48454F",
                 text: "#E6E1E9", textMuted: "#CAC4D0", accent: "#CFBDFE", onAccent: "#36265D", accentSoft: "#4D3D75", onAccentSoft: "#E9DDFF",
                 accent2: "#FFB4A8", danger: "#FFB4AB", onDanger: "#690005", decor: ["#2E2645", "#3A2F57", "#24304A", "#FFB4A8"] }),
        P.make({ name: "Ámbar", bg: "#17130E", surface: "#231F19", surfaceHigh: "#2E2922", surfaceLow: "#1D1914", outline: "#51453A",
                 text: "#ECE0D4", textMuted: "#D5C4B5", accent: "#FFB95C", onAccent: "#462A00", accentSoft: "#643F00", onAccentSoft: "#FFDDB5",
                 accent2: "#A6D0B6", danger: "#FFB4AB", onDanger: "#690005", decor: ["#3D2A12", "#4A3418", "#3A2420", "#A6D0B6"] }),
        P.make({ name: "Claro", dark: false, bg: "#F6FBF1", surface: "#ECF0E6", surfaceHigh: "#E1E6DC", surfaceLow: "#F0F4EB", outline: "#C2C9BD",
                 text: "#191D17", textMuted: "#42493F", accent: "#3B6939", onAccent: "#FFFFFF", accentSoft: "#BCF0B4", onAccentSoft: "#002204",
                 accent2: "#8A4A5F", danger: "#BA1A1A", onDanger: "#FFFFFF", shadow: "#33402E", decor: ["#CDE8C5", "#B5D9AE", "#C4E3E0", "#FFD9E2"] })
    ]

    dynamicDark: true
    fromMaterial: (m, base) => P.make({
        name: "Dinámica", dark: true, bg: m.background, surface: m.surface_container, surfaceHigh: m.surface_container_high,
        surfaceLow: m.surface_container_low, outline: m.outline_variant, text: m.on_surface, textMuted: m.on_surface_variant,
        accent: m.primary, onAccent: m.on_primary, accentSoft: m.primary_container, onAccentSoft: m.on_primary_container,
        accent2: m.tertiary, danger: m.error, onDanger: m.on_error,
        decor: [m.primary_container, m.secondary_container, m.tertiary_container, m.tertiary]
    })

    fontDisplay: Fonts.robotoFlex
    fontBody: Fonts.robotoFlex
    fontMono: Fonts.plexMono
    displayWeight: Font.Black
    bodyWeight: Font.Medium
    displaySpacing: -2

    radius: 32
    radiusControl: 20
    shadow: "none"
    morph: true

    barPosition: "top"
    barMode: "islands"
    barSize: 48
    controlCenter: "right"
    launcher: "grid"
    lock: "center"
    clock: "big"

    toggle: "expressive"
    slider: "thick"
    progress: "wavy"

    durFast: 180
    durNormal: 380
    durSlow: 600
    easing: Easing.OutBack
    overshoot: 1.25
    enter: "pop"
}
