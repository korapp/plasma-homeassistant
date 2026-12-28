import { isActiveState } from "states.mjs"

export function EntityUpdate(config = {}, update = {}, entity = {}, options = {}) {
    this.attributes = Object.assign({}, entity.attributes, update.a)
    this.state = update.s || entity.state || ''
    this.icon = config.icon || this.attributes.icon || options.iconProvider?.(this, config) || ''
    this.active = isActiveState(config.domain, this.state)
    this.value = options.valueFormatter?.(this, config) ?? ''
}

export function Entity(config = {}, data = {}, options = {}) {
    Object.assign(this, new EntityUpdate(config, data, undefined, options))
    this.entity_id = config.entity_id
    this.name = config.name || this.attributes.friendly_name || ''
    this.attribute = config.attribute || ''
    this.default_action = config.default_action || {}
    this.dclick_action = config.dclick_action || {}
    this.scroll_action = config.scroll_action || {}
    this.display = config.display ?? 1
    this.domain = config.domain || ''
}

export function ConfigEntity(config = {}) {
    Object.defineProperties(this, {
        entity_id: {
            enumerable: true,
            get: function() { return this[Symbol.for('entity_id')] },
            set: function(id) {
                this[Symbol.for('entity_id')] = id
                this[Symbol.for('domain')] = id.substring(0, id.indexOf('.'))
                updateAction(this, 'default_action')
                updateAction(this, 'dclick_action')
                updateAction(this, 'scroll_action')
            }
        },
        domain: {
            enumerable: true,
            get: function() { return this[Symbol.for('domain')] }
        }
    });

    addActionProperty(this, 'default_action')
    addActionProperty(this, 'dclick_action')
    addActionProperty(this, 'scroll_action')

    this.entity_id = config.entity_id || ''
    this.name = config.name
    this.icon = config.icon
    this.attribute = config.attribute
    this.display = config.display ?? 1
    this.default_action = config.default_action
    this.dclick_action = config.dclick_action
    this.scroll_action = config.scroll_action
    this.notify = config.notify
    this.value_number_precision = config.value_number_precision
}

export function EntityAction(entity, action = {}) {
    this.service = action.service,
    this.domain = action.domain || entity.domain,
    this.target = action.target || { entity_id: entity.entity_id },
    this.data = action.data,
    this.data_field = action.data_field
}

function addActionProperty(o, name) {
    const actionSymbol = Symbol(name)
    Object.defineProperty(o, name, {
        enumerable: true,
        get: function() { return o[actionSymbol] },
        set: function(action) {
            o[actionSymbol] = !action?.service ? undefined : new EntityAction(o, action)
        }
    })
}

function updateAction(o, name) {
    if (!o[name]) return
    if (o.domain !== o[name].domain) return o[name] = undefined
    o[name].target.entity_id = o.entity_id
}
