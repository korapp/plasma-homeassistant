.pragma library

Promise.withResolvers = Promise.withResolvers || function () {
    const d = {}
    d.promise = new Promise((res, rej) => {
        d.resolve = res
        d.reject = rej
    })
    return d
}