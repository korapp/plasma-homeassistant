.pragma library

const byteToReal = b => b / 255
const realToByte = r => Math.round(r * 255)

const rgb = {
    fromHa: rgb => Qt.rgba(...rgb.map?.(byteToReal), 1),
    toHa: ({r, g, b} = {}) => [r, g, b].map(realToByte)
}

const hs = {
    fromHa: ([h, s] = []) => Qt.hsla(h / 360, s / 100, 1, 1),
    toHa: c => [c.hsvHue * 360, c.hsvSaturation * 100]
}

function fromEntity(entity) {
    const haRgb = entity?.attributes?.rgb_color
    if (haRgb) return rgb.fromHa(haRgb)
}

function haveSimilarLightness(c1, c2, threshold = 0.2) {
    return Math.abs(c1?.hslLightness - c2?.hslLightness) < threshold
}
