/// Complex numbers kept as two arrays, the real parts and the imaginary parts.
@frozen public struct Split<T: Real> {
    /// The real parts.
    public var real: UnsafeMutablePointer<T>
    /// The imaginary parts.
    public var imaginary: UnsafeMutablePointer<T>

    /// Two arrays as one of complex numbers.
    @inlinable public init(real: UnsafeMutablePointer<T>, imaginary: UnsafeMutablePointer<T>) {
        (self.real, self.imaginary) = (real, imaginary)
    }

    /// The pair of pointers a C structure of the two holds, at an address.
    @inlinable public init(at address: UnsafeRawPointer) {
        real = address.load(as: UnsafeMutablePointer<T>.self)
        imaginary = address.load(fromByteOffset: MemoryLayout<UnsafeMutablePointer<T>>.stride, as: UnsafeMutablePointer<T>.self)
    }

    /// The number at an index.
    @inlinable public subscript(i: Int) -> (T, T) {
        get { (real[i], imaginary[i]) }
        nonmutating set { (real[i], imaginary[i]) = newValue }
    }

    /// `c[n] = f(a[n])`.
    @inlinable public static func map(_ a: Split, _ ia: Int, into c: Split, _ ic: Int, count: UInt, _ f: ((T, T)) -> (T, T)) {
        for n in 0..<Int(count) { c[n * ic] = f(a[n * ia]) }
    }

    /// `c[n] = f(a[n], b[n])`.
    @inlinable public static func map(_ a: Split, _ ia: Int, _ b: Split, _ ib: Int, into c: Split, _ ic: Int, count: UInt,
                                      _ f: ((T, T), (T, T)) -> (T, T)) {
        for n in 0..<Int(count) { c[n * ic] = f(a[n * ia], b[n * ib]) }
    }

    /// `c[n] = f(a[n], b[n])`, `b` being real.
    @inlinable public static func map(_ a: Split, _ ia: Int, real b: UnsafePointer<T>, _ ib: Int, into c: Split, _ ic: Int,
                                      count: UInt, _ f: ((T, T), T) -> (T, T)) {
        for n in 0..<Int(count) { c[n * ic] = f(a[n * ia], b[n * ib]) }
    }

    /// `c[n] = f(a[n])`, a real result.
    @inlinable public static func map(_ a: Split, _ ia: Int, into c: UnsafeMutablePointer<T>, _ ic: Int, count: UInt,
                                      _ f: ((T, T)) -> T) {
        for n in 0..<Int(count) { c[n * ic] = f(a[n * ia]) }
    }

    /// The sum of the products of pairs, the first of each conjugated when asked, kept in double precision.
    @inlinable public static func dot(_ a: Split, _ ia: Int, _ b: Split, _ ib: Int, count: UInt, conjugate: Bool) -> (T, T) {
        var re = 0.0, im = 0.0
        for n in 0..<Int(count) {
            let ar = Double(a.real[n * ia]), ai = Double(a.imaginary[n * ia]) * (conjugate ? -1 : 1)
            let br = Double(b.real[n * ib]), bi = Double(b.imaginary[n * ib])
            re += ar * br - ai * bi
            im += ar * bi + ai * br
        }
        return (T(re), T(im))
    }

    /// Pairs of numbers side by side, split into the two arrays.
    @inlinable public static func split(_ pairs: UnsafePointer<T>, _ stride: Int, into z: Split, _ iz: Int, count: UInt) {
        for n in 0..<Int(count) { z[n * iz] = (pairs[n * stride], pairs[n * stride + 1]) }
    }

    /// The two arrays put side by side as pairs.
    @inlinable public static func join(_ z: Split, _ iz: Int, into pairs: UnsafeMutablePointer<T>, _ stride: Int, count: UInt) {
        for n in 0..<Int(count) { (pairs[n * stride], pairs[n * stride + 1]) = z[n * iz] }
    }
}

/// Arithmetic on complex numbers as pairs.
public enum Complex {
    /// The product of two numbers.
    @inlinable public static func multiply<T: Real>(_ a: (T, T), _ b: (T, T)) -> (T, T) {
        (a.0 * b.0 - a.1 * b.1, a.0 * b.1 + a.1 * b.0)
    }

    /// `a` divided by `b`.
    @inlinable public static func divide<T: Real>(_ a: (T, T), by b: (T, T)) -> (T, T) {
        let d = b.0 * b.0 + b.1 * b.1
        return ((a.0 * b.0 + a.1 * b.1) / d, (a.1 * b.0 - a.0 * b.1) / d)
    }

    /// A number with its imaginary part turned about.
    @inlinable public static func conjugate<T: Real>(_ a: (T, T)) -> (T, T) { (a.0, -a.1) }
}
