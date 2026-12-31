export function fromObject({ resources }) {
    return {
        get({ attributes: { device_class = '_' } = {}, state } = {}, { domain } = {}) {
            if (!domain) return ''
            const def = resources[domain][device_class]
            return def.state?.[state] || def.default
        }
    }
}