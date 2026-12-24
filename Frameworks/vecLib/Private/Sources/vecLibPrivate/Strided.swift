/// Loops over vectors whose elements are a stride apart, which is how every function here is given its data.
/// A count is of elements; a stride may be negative or zero.
public enum Strided {
    /// `c[n] = f(a[n])`.
    @inlinable public static func map<A, C>(_ a: UnsafePointer<A>, _ ia: Int, into c: UnsafeMutablePointer<C>, _ ic: Int, count: UInt,
                                            _ f: (A) -> C) {
        for n in 0..<Int(count) { c[n * ic] = f(a[n * ia]) }
    }

    /// `c[n] = f(a[n], b[n])`.
    @inlinable public static func map<A, B, C>(_ a: UnsafePointer<A>, _ ia: Int, _ b: UnsafePointer<B>, _ ib: Int,
                                               into c: UnsafeMutablePointer<C>, _ ic: Int, count: UInt, _ f: (A, B) -> C) {
        for n in 0..<Int(count) { c[n * ic] = f(a[n * ia], b[n * ib]) }
    }

    /// `d[n] = f(a[n], b[n], c[n])`.
    @inlinable public static func map<T>(_ a: UnsafePointer<T>, _ ia: Int, _ b: UnsafePointer<T>, _ ib: Int, _ c: UnsafePointer<T>,
                                         _ ic: Int, into d: UnsafeMutablePointer<T>, _ id: Int, count: UInt, _ f: (T, T, T) -> T) {
        for n in 0..<Int(count) { d[n * id] = f(a[n * ia], b[n * ib], c[n * ic]) }
    }

    /// `e[n] = f(a[n], b[n], c[n], d[n])`.
    @inlinable public static func map<T>(_ a: UnsafePointer<T>, _ ia: Int, _ b: UnsafePointer<T>, _ ib: Int, _ c: UnsafePointer<T>,
                                         _ ic: Int, _ d: UnsafePointer<T>, _ id: Int, into e: UnsafeMutablePointer<T>, _ ie: Int,
                                         count: UInt, _ f: (T, T, T, T) -> T) {
        for n in 0..<Int(count) { e[n * ie] = f(a[n * ia], b[n * ib], c[n * ic], d[n * id]) }
    }

    /// `c[n] = f(n)`.
    @inlinable public static func fill<C>(_ c: UnsafeMutablePointer<C>, _ ic: Int, count: UInt, _ f: (Int) -> C) {
        for n in 0..<Int(count) { c[n * ic] = f(n) }
    }

    /// What `step` makes of the elements in turn, starting from `start`. Sums are kept in double precision.
    @inlinable public static func reduce<T: Real>(_ a: UnsafePointer<T>, _ ia: Int, count: UInt, from start: Double,
                                                  _ step: (Double, Double) -> Double) -> Double {
        var result = start
        for n in 0..<Int(count) { result = step(result, Double(a[n * ia])) }
        return result
    }

    /// The same over pairs of elements.
    @inlinable public static func reduce<T: Real>(_ a: UnsafePointer<T>, _ ia: Int, _ b: UnsafePointer<T>, _ ib: Int, count: UInt,
                                                  _ step: (Double, Double, Double) -> Double) -> Double {
        var result = 0.0
        for n in 0..<Int(count) { result = step(result, Double(a[n * ia]), Double(b[n * ib])) }
        return result
    }

    /// The element `better` prefers to every one before it, and where it is counted in elements of the array, not
    /// of the vector. Of nothing, `start` at 0.
    @inlinable public static func best<T: Real>(_ a: UnsafePointer<T>, _ ia: Int, count: UInt, from start: T, of value: (T) -> T,
                                                _ better: (T, T) -> Bool) -> (T, UInt) {
        var best = start, at = 0
        for n in 0..<Int(count) {
            let v = value(a[n * ia])
            if better(v, best) { (best, at) = (v, n * ia) }
        }
        return (best, UInt(bitPattern: at))
    }
}
