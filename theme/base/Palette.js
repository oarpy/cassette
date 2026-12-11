.pragma library

// Palette schema shared by every style.
//
//   name                 human readable name shown in Settings
//   dark                 true when text is light on dark surfaces
//   bg                   base colour of the desktop / wallpaper decor
//   onBg, onBgMuted      text drawn straight on the wallpaper
//   surface              panels (bar islands, launcher, control center…)
//   surfaceHigh          nested containers (tiles, inputs, cards)
//   surfaceLow           subtle fills (tracks, hover)
//   outline              borders and dividers
//   text, textMuted      text on surfaces
//   accent, onAccent     primary emphasis
//   accentSoft, onAccentSoft   tonal emphasis (containers)
//   accent2              secondary/tertiary emphasis
//   danger, onDanger     destructive and error states
//   shadow, shadowLight  shadow colours (hard, soft, neumorphic)
//   decor                four colours used by the style's wallpaper decor

function make(p) {
    const out = Object.assign({
        name: "",
        dark: true,
        danger: "#E5484D",
        onDanger: "#FFFFFF",
        shadow: "#000000",
        shadowLight: "#FFFFFF"
    }, p);
    if (!out.onBg) out.onBg = out.text;
    if (!out.onBgMuted) out.onBgMuted = out.textMuted;
    if (!out.accentSoft) out.accentSoft = out.surfaceHigh;
    if (!out.onAccentSoft) out.onAccentSoft = out.text;
    if (!out.decor) out.decor = [out.accent, out.accent2, out.accentSoft, out.surfaceHigh];
    return out;
}

function hexToRgb(hex) {
    const h = hex.replace("#", "");
    const s = h.length === 8 ? h.slice(2) : h;
    return [parseInt(s.slice(0, 2), 16), parseInt(s.slice(2, 4), 16), parseInt(s.slice(4, 6), 16)];
}

function rgbToHex(r, g, b) {
    const c = v => Math.max(0, Math.min(255, Math.round(v))).toString(16).padStart(2, "0");
    return "#" + c(r) + c(g) + c(b);
}

// Linear blend between two "#rrggbb" colours.
function mix(a, b, t) {
    const x = hexToRgb(a), y = hexToRgb(b);
    return rgbToHex(x[0] + (y[0] - x[0]) * t, x[1] + (y[1] - x[1]) * t, x[2] + (y[2] - x[2]) * t);
}

// "#rrggbb" + alpha (0..1) -> Qt's "#aarrggbb".
function alpha(hex, a) {
    const s = hex.replace("#", "");
    const rgb = s.length === 8 ? s.slice(2) : s;
    return "#" + Math.round(a * 255).toString(16).padStart(2, "0") + rgb;
}

// Relative luminance, used to pick readable foregrounds on dynamic colours.
function luminance(hex) {
    const ch = hexToRgb(hex).map(v => {
        v /= 255;
        return v <= 0.03928 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4);
    });
    return 0.2126 * ch[0] + 0.7152 * ch[1] + 0.0722 * ch[2];
}

function readableOn(hex, light, dark) {
    return luminance(hex) > 0.4 ? (dark || "#111111") : (light || "#FFFFFF");
}
