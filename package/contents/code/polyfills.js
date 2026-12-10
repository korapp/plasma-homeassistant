.pragma library

Promise.withResolvers = Promise.withResolvers || function () {
    const d = {}
    d.promise = new Promise((res, rej) => {
        d.resolve = res
        d.reject = rej
    })
    return d
}

Promise.prototype.finally = Promise.prototype.finally || function (fn) {
    const onFinally = callback => Promise.resolve(fn()).then(callback)
    return this.then(
        result => onFinally(() => result),
        reason => onFinally(() => Promise.reject(reason))
    );
}

Map.prototype.getOrInsert = Map.prototype.getOrInsert || function (key, defaultValue) {
    if(!this.has(key)) this.set(key, defaultValue)
    return this.get(key)
}