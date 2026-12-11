import QtQuick

// The contract every visual style fulfils.
//
// A style is *data*: colours, type, geometry, layout choices and motion. It never
// contains UI code. Components and modules read these values through the Theme
// singleton, so adding a new style means adding one file in theme/styles and one
// decor in modules/wallpaper/decor — nothing else has to change.
QtObject {
    // ----- identity -------------------------------------------------------
    property string key: ""
    property string name: ""
    property string tagline: ""

    // ----- colour ---------------------------------------------------------
    // Exactly four curated palettes (see Palette.js for the schema).
    property var palettes: []
    // Which matugen scheme feeds the dynamic palette.
    property bool dynamicDark: true
    // Maps a matugen scheme (object of material roles -> "#rrggbb") into this
    // style's palette schema. `base` is palettes[0], useful for non-colour keys.
    property var fromMaterial: (m, base) => base

    // ----- typography -----------------------------------------------------
    property string fontDisplay: "sans-serif"
    property string fontBody: "sans-serif"
    property string fontMono: "monospace"
    property int displayWeight: Font.Bold
    property int bodyWeight: Font.Normal
    property real displayScale: 1.0
    property real bodyScale: 1.0
    property real displaySpacing: 0
    property bool upperLabels: false
    property real labelSpacing: 0

    // ----- geometry -------------------------------------------------------
    property real radius: 24          // panels
    property real radiusControl: 14   // buttons, inputs, tiles
    property real radiusChip: 999     // chips, pills (clamped to height/2)
    property real borderWidth: 0
    property real spacing: 12
    property real padding: 20
    // none | soft | hard | neumorph | glow
    property string shadow: "soft"
    property real shadowOffset: 6
    property bool glass: false        // translucent panels, relies on compositor blur
    property bool gloss: false        // Y2K style highlight on surfaces
    property bool scanlines: false    // CRT overlay on surfaces
    property bool morph: false        // Material 3 Expressive shape morphing

    // ----- layout ---------------------------------------------------------
    property string barPosition: "top"     // top | bottom | left
    property string barMode: "islands"     // islands | full
    property int barSize: 52
    property string controlCenter: "right" // right | center | bottom
    property string launcher: "grid"       // grid | list
    property string lock: "center"         // center | split
    property string clock: "big"           // big | capsule | blocks | terminal | thin | pixel | stacked
    property string clockAlign: "left"     // left | center
    property bool dock: true

    // ----- controls -------------------------------------------------------
    property string toggle: "pill"     // expressive | pill | square | text | check | capsule
    property string slider: "bar"      // thick | bar | ticks | line | capsule
    property string progress: "bar"    // wavy | bar | ticks | line

    // ----- motion ---------------------------------------------------------
    property int durFast: 150
    property int durNormal: 300
    property int durSlow: 520
    property int easing: Easing.OutCubic
    property real overshoot: 1.0
    // slide | pop | fade | drop | type | blur | shine | press
    property string enter: "slide"
    // Pixel snapping for positions (0 disables). Gives stepped motion.
    property int snap: 0
}
