.pragma library

const byteToReal = b => b / 255
const realToByte = r => Math.round(r * 255)

const rgb = {
    fromHa: (rgb = [0,0,0]) => Qt.rgba(...rgb.map?.(byteToReal), 1),
    toHa: ({r, g, b} = {}) => [r, g, b].map(realToByte)
}

const hs = {
    fromHa: ([h, s] = [0,0]) => Qt.hsla(h / 360, s / 100, 1, 1),
    toHa: c => [c.hsvHue * 360, c.hsvSaturation * 100]
}

function fromEntity(entity) {
    const haRgb = entity?.attributes?.rgb_color
    if (haRgb) return rgb.fromHa(haRgb)
}

function haveSimilarLightness(c1, c2, threshold = 0.2) {
    return Math.abs(c1?.hslLightness - c2?.hslLightness) < threshold
}

// @see {@link https://tannerhelland.com/2012/09/18/convert-temperature-rgb-algorithm-code.html}
function kelvinToColor(k) {
    k = Math.min(Math.max(k, 2000), 40000) / 100
    const r = (k <= 66 ? 255 : 329.7 * Math.pow(k - 60, -0.133)) / 255
    const g = (k <= 66 ? 99.47 * Math.log(k) - 161.12 : 288.12 * Math.pow(k - 60, -0.0755)) / 255
    const b = (k >= 66 ? 255 : k <= 19 ? 0 : 138.52 * Math.log(k - 10) - 305.04) / 255
    return Qt.rgba(r, g, b, 1)
}
