.pragma library

// Radial shape generators for Material 3 Expressive shape morphing.
// Every shape returns the same number of points so any two can be interpolated.

const N = 96;

function radius(name, t) {
    const a = t + Math.PI / 2;
    switch (name) {
    case "cookie4": return 1 + 0.1 * Math.cos(4 * a);
    case "cookie6": return 1 + 0.085 * Math.cos(6 * a);
    case "cookie9": return 1 + 0.07 * Math.cos(9 * a);
    case "cookie12": return 1 + 0.055 * Math.cos(12 * a);
    case "clover4": return 0.6 + 0.4 * Math.pow(Math.abs(Math.cos(2 * a)), 0.55);
    case "clover8": return 0.78 + 0.22 * Math.pow(Math.abs(Math.cos(4 * a)), 0.6);
    case "sunny": return 0.86 + 0.14 * Math.pow((1 + Math.cos(8 * a)) / 2, 1.6);
    case "burst": return 0.72 + 0.28 * Math.pow((1 + Math.cos(12 * a)) / 2, 3);
    case "flower": return 0.72 + 0.28 * Math.pow(Math.abs(Math.cos(4 * a)), 0.8);
    case "squircle": return 1 / Math.pow(Math.pow(Math.abs(Math.cos(t)), 4.2) + Math.pow(Math.abs(Math.sin(t)), 4.2), 1 / 4.2);
    case "pentagon": {
        const u = ((a % (2 * Math.PI / 5)) + 2 * Math.PI / 5) % (2 * Math.PI / 5) - Math.PI / 5;
        return 0.25 + 0.75 * Math.cos(Math.PI / 5) / Math.cos(u);
    }
    default: return 1;
    }
}

function points(name) {
    const rs = [];
    let max = 0;
    for (let i = 0; i < N; i++) {
        const r = radius(name, -Math.PI / 2 + 2 * Math.PI * i / N);
        rs.push(r);
        max = Math.max(max, r);
    }
    return rs.map(r => r / max);
}

const cache = {};
function get(name) {
    if (!cache[name])
        cache[name] = points(name);
    return cache[name];
}

// Polyline for a morph between two shapes at progress p, inside w×h, rotated.
function polyline(from, to, p, w, h, rot) {
    const a = get(from), b = get(to);
    const out = [];
    for (let i = 0; i <= N; i++) {
        const k = i % N;
        const r = a[k] + (b[k] - a[k]) * p;
        const t = -Math.PI / 2 + 2 * Math.PI * k / N + rot;
        out.push(Qt.point(w / 2 + w / 2 * r * Math.cos(t), h / 2 + h / 2 * r * Math.sin(t)));
    }
    return out;
}
