const locale = Qt.locale()

export function formatNumber(value, precision) {
    if (!(precision >=0)) return value
    const n = +value
    return isNaN(n) ? value : n.toLocaleString(locale, "f", precision)
}

export function formatNumberWithUnit(value, precision, unit) {
    return formatNumber(value, precision) + (unit === '%' ? locale.percent : ' ' + unit)
}

export function getDefaultPrecision(value, maxSignificantDigits = 3) {
    const dotIdx = value.indexOf(".")
    if (dotIdx === -1) return 0
    const fractionDigits = value.length - dotIdx - 1
    const integerDigits = dotIdx - value.startsWith("-")
    return Math.min(Math.max(maxSignificantDigits - integerDigits, 0), fractionDigits)
}