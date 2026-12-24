import vecLibPrivate

// vDSP's complex vectors, each two arrays: one of real parts, one of imaginary parts.

/// Pairs of numbers into two arrays.
@c
public func vDSP_ctoz(_ c: UnsafePointer<Float>, _ ic: Int, _ z: UnsafeRawPointer, _ iz: Int, _ n: UInt) {
    Split<Float>.split(c, ic, into: Split(at: z), iz, count: n)
}

/// Pairs of numbers into two arrays.
@c
public func vDSP_ctozD(_ c: UnsafePointer<Double>, _ ic: Int, _ z: UnsafeRawPointer, _ iz: Int, _ n: UInt) {
    Split<Double>.split(c, ic, into: Split(at: z), iz, count: n)
}

/// Two arrays into pairs of numbers.
@c
public func vDSP_ztoc(_ z: UnsafeRawPointer, _ iz: Int, _ c: UnsafeMutablePointer<Float>, _ ic: Int, _ n: UInt) {
    Split<Float>.join(Split(at: z), iz, into: c, ic, count: n)
}

/// Two arrays into pairs of numbers.
@c
public func vDSP_ztocD(_ z: UnsafeRawPointer, _ iz: Int, _ c: UnsafeMutablePointer<Double>, _ ic: Int, _ n: UInt) {
    Split<Double>.join(Split(at: z), iz, into: c, ic, count: n)
}

/// The squares of complex numbers' magnitudes.
@c
public func vDSP_zvmags(_ a: UnsafeRawPointer, _ ia: Int, _ c: UnsafeMutablePointer<Float>, _ ic: Int, _ n: UInt) {
    Split<Float>.map(Split(at: a), ia, into: c, ic, count: n) { $0.0 * $0.0 + $0.1 * $0.1 }
}

/// The squares of complex numbers' magnitudes.
@c
public func vDSP_zvmagsD(_ a: UnsafeRawPointer, _ ia: Int, _ c: UnsafeMutablePointer<Double>, _ ic: Int, _ n: UInt) {
    Split<Double>.map(Split(at: a), ia, into: c, ic, count: n) { $0.0 * $0.0 + $0.1 * $0.1 }
}

/// The magnitudes of complex numbers.
@c
public func vDSP_zvabs(_ a: UnsafeRawPointer, _ ia: Int, _ c: UnsafeMutablePointer<Float>, _ ic: Int, _ n: UInt) {
    Split<Float>.map(Split(at: a), ia, into: c, ic, count: n) { Float.hypot($0.0, $0.1) }
}

/// The magnitudes of complex numbers.
@c
public func vDSP_zvabsD(_ a: UnsafeRawPointer, _ ia: Int, _ c: UnsafeMutablePointer<Double>, _ ic: Int, _ n: UInt) {
    Split<Double>.map(Split(at: a), ia, into: c, ic, count: n) { Double.hypot($0.0, $0.1) }
}

/// The angles of complex numbers.
@c
public func vDSP_zvphas(_ a: UnsafeRawPointer, _ ia: Int, _ c: UnsafeMutablePointer<Float>, _ ic: Int, _ n: UInt) {
    Split<Float>.map(Split(at: a), ia, into: c, ic, count: n) { Float.atan2($0.1, $0.0) }
}

/// The angles of complex numbers.
@c
public func vDSP_zvphasD(_ a: UnsafeRawPointer, _ ia: Int, _ c: UnsafeMutablePointer<Double>, _ ic: Int, _ n: UInt) {
    Split<Double>.map(Split(at: a), ia, into: c, ic, count: n) { Double.atan2($0.1, $0.0) }
}

/// The sums of two complex vectors' elements.
@c
public func vDSP_zvadd(_ a: UnsafeRawPointer, _ ia: Int, _ b: UnsafeRawPointer, _ ib: Int, _ c: UnsafeRawPointer,
                       _ ic: Int, _ n: UInt) {
    Split<Float>.map(Split(at: a), ia, Split(at: b), ib, into: Split(at: c), ic, count: n) { ($0.0 + $1.0, $0.1 + $1.1) }
}

/// The sums of two complex vectors' elements.
@c
public func vDSP_zvaddD(_ a: UnsafeRawPointer, _ ia: Int, _ b: UnsafeRawPointer, _ ib: Int, _ c: UnsafeRawPointer,
                        _ ic: Int, _ n: UInt) {
    Split<Double>.map(Split(at: a), ia, Split(at: b), ib, into: Split(at: c), ic, count: n) { ($0.0 + $1.0, $0.1 + $1.1) }
}

/// The first complex vector less the second.
@c
public func vDSP_zvsub(_ a: UnsafeRawPointer, _ ia: Int, _ b: UnsafeRawPointer, _ ib: Int, _ c: UnsafeRawPointer,
                       _ ic: Int, _ n: UInt) {
    Split<Float>.map(Split(at: a), ia, Split(at: b), ib, into: Split(at: c), ic, count: n) { ($0.0 - $1.0, $0.1 - $1.1) }
}

/// The first complex vector less the second.
@c
public func vDSP_zvsubD(_ a: UnsafeRawPointer, _ ia: Int, _ b: UnsafeRawPointer, _ ib: Int, _ c: UnsafeRawPointer,
                        _ ic: Int, _ n: UInt) {
    Split<Double>.map(Split(at: a), ia, Split(at: b), ib, into: Split(at: c), ic, count: n) { ($0.0 - $1.0, $0.1 - $1.1) }
}

// The last argument of -1 conjugates the first vector.
/// The products of two complex vectors' elements, the first conjugated when asked.
@c
public func vDSP_zvmul(_ a: UnsafeRawPointer, _ ia: Int, _ b: UnsafeRawPointer, _ ib: Int, _ c: UnsafeRawPointer,
                       _ ic: Int, _ n: UInt, _ conjugate: Int32) {
    let flip = conjugate == -1
    Split<Float>.map(Split(at: a), ia, Split(at: b), ib, into: Split(at: c), ic,
        count: n) { Complex.multiply(flip ? Complex.conjugate($0) : $0, $1) }
}

/// The products of two complex vectors' elements, the first conjugated when asked.
@c
public func vDSP_zvmulD(_ a: UnsafeRawPointer, _ ia: Int, _ b: UnsafeRawPointer, _ ib: Int, _ c: UnsafeRawPointer,
                        _ ic: Int, _ n: UInt, _ conjugate: Int32) {
    let flip = conjugate == -1
    Split<Double>.map(Split(at: a), ia, Split(at: b), ib, into: Split(at: c), ic,
        count: n) { Complex.multiply(flip ? Complex.conjugate($0) : $0, $1) }
}

// The second vector times the conjugate of the first.
/// The second complex vector times the conjugate of the first.
@c
public func vDSP_zvcmul(_ a: UnsafeRawPointer, _ ia: Int, _ b: UnsafeRawPointer, _ ib: Int, _ c: UnsafeRawPointer,
                        _ ic: Int, _ n: UInt) {
    Split<Float>.map(Split(at: a), ia, Split(at: b), ib, into: Split(at: c), ic,
        count: n) { Complex.multiply(Complex.conjugate($0), $1) }
}

/// The second complex vector times the conjugate of the first.
@c
public func vDSP_zvcmulD(_ a: UnsafeRawPointer, _ ia: Int, _ b: UnsafeRawPointer, _ ib: Int, _ c: UnsafeRawPointer,
                         _ iC: Int, _ n: UInt) {
    Split<Double>.map(Split(at: a), ia, Split(at: b), ib, into: Split(at: c), iC,
        count: n) { Complex.multiply(Complex.conjugate($0), $1) }
}

// The first vector is the divisor.
/// The second complex vector divided by the first.
@c
public func vDSP_zvdiv(_ b: UnsafeRawPointer, _ ib: Int, _ a: UnsafeRawPointer, _ ia: Int, _ c: UnsafeRawPointer,
                       _ ic: Int, _ n: UInt) {
    Split<Float>.map(Split(at: b), ib, Split(at: a), ia, into: Split(at: c), ic, count: n) { Complex.divide($1, by: $0) }
}

/// The second complex vector divided by the first.
@c
public func vDSP_zvdivD(_ b: UnsafeRawPointer, _ ib: Int, _ a: UnsafeRawPointer, _ ia: Int, _ c: UnsafeRawPointer,
                        _ ic: Int, _ n: UInt) {
    Split<Double>.map(Split(at: b), ib, Split(at: a), ia, into: Split(at: c), ic, count: n) { Complex.divide($1, by: $0) }
}

/// The conjugates of complex numbers.
@c
public func vDSP_zvconj(_ a: UnsafeRawPointer, _ ia: Int, _ c: UnsafeRawPointer, _ ic: Int, _ n: UInt) {
    Split<Float>.map(Split(at: a), ia, into: Split(at: c), ic, count: n) { Complex.conjugate($0) }
}

/// The conjugates of complex numbers.
@c
public func vDSP_zvconjD(_ a: UnsafeRawPointer, _ ia: Int, _ c: UnsafeRawPointer, _ ic: Int, _ n: UInt) {
    Split<Double>.map(Split(at: a), ia, into: Split(at: c), ic, count: n) { Complex.conjugate($0) }
}

/// A complex vector negated.
@c
public func vDSP_zvneg(_ a: UnsafeRawPointer, _ ia: Int, _ c: UnsafeRawPointer, _ ic: Int, _ n: UInt) {
    Split<Float>.map(Split(at: a), ia, into: Split(at: c), ic, count: n) { (-$0.0, -$0.1) }
}

/// A complex vector negated.
@c
public func vDSP_zvnegD(_ a: UnsafeRawPointer, _ ia: Int, _ c: UnsafeRawPointer, _ ic: Int, _ n: UInt) {
    Split<Double>.map(Split(at: a), ia, into: Split(at: c), ic, count: n) { (-$0.0, -$0.1) }
}

/// Copies a complex vector.
@c
public func vDSP_zvmov(_ a: UnsafeRawPointer, _ ia: Int, _ c: UnsafeRawPointer, _ ic: Int, _ n: UInt) {
    Split<Float>.map(Split(at: a), ia, into: Split(at: c), ic, count: n) { $0 }
}

/// Copies a complex vector.
@c
public func vDSP_zvmovD(_ a: UnsafeRawPointer, _ ia: Int, _ c: UnsafeRawPointer, _ ic: Int, _ n: UInt) {
    Split<Double>.map(Split(at: a), ia, into: Split(at: c), ic, count: n) { $0 }
}

/// A complex vector plus a real one.
@c
public func vDSP_zrvadd(_ a: UnsafeRawPointer, _ ia: Int, _ b: UnsafePointer<Float>, _ ib: Int, _ c: UnsafeRawPointer,
                        _ ic: Int, _ n: UInt) {
    Split<Float>.map(Split(at: a), ia, real: b, ib, into: Split(at: c), ic, count: n) { ($0.0 + $1, $0.1) }
}

/// A complex vector plus a real one.
@c
public func vDSP_zrvaddD(_ a: UnsafeRawPointer, _ ia: Int, _ b: UnsafePointer<Double>, _ ib: Int, _ c: UnsafeRawPointer,
                         _ ic: Int, _ n: UInt) {
    Split<Double>.map(Split(at: a), ia, real: b, ib, into: Split(at: c), ic, count: n) { ($0.0 + $1, $0.1) }
}

/// A complex vector less a real one.
@c
public func vDSP_zrvsub(_ a: UnsafeRawPointer, _ ia: Int, _ b: UnsafePointer<Float>, _ ib: Int, _ c: UnsafeRawPointer,
                        _ ic: Int, _ n: UInt) {
    Split<Float>.map(Split(at: a), ia, real: b, ib, into: Split(at: c), ic, count: n) { ($0.0 - $1, $0.1) }
}

/// A complex vector less a real one.
@c
public func vDSP_zrvsubD(_ a: UnsafeRawPointer, _ ia: Int, _ b: UnsafePointer<Double>, _ ib: Int, _ c: UnsafeRawPointer,
                         _ ic: Int, _ n: UInt) {
    Split<Double>.map(Split(at: a), ia, real: b, ib, into: Split(at: c), ic, count: n) { ($0.0 - $1, $0.1) }
}

/// A complex vector times a real one.
@c
public func vDSP_zrvmul(_ a: UnsafeRawPointer, _ ia: Int, _ b: UnsafePointer<Float>, _ ib: Int, _ c: UnsafeRawPointer,
                        _ ic: Int, _ n: UInt) {
    Split<Float>.map(Split(at: a), ia, real: b, ib, into: Split(at: c), ic, count: n) { ($0.0 * $1, $0.1 * $1) }
}

/// A complex vector times a real one.
@c
public func vDSP_zrvmulD(_ a: UnsafeRawPointer, _ ia: Int, _ b: UnsafePointer<Double>, _ ib: Int, _ c: UnsafeRawPointer,
                         _ ic: Int, _ n: UInt) {
    Split<Double>.map(Split(at: a), ia, real: b, ib, into: Split(at: c), ic, count: n) { ($0.0 * $1, $0.1 * $1) }
}

/// A complex vector divided by a real one.
@c
public func vDSP_zrvdiv(_ a: UnsafeRawPointer, _ ia: Int, _ b: UnsafePointer<Float>, _ ib: Int, _ c: UnsafeRawPointer,
                        _ ic: Int, _ n: UInt) {
    Split<Float>.map(Split(at: a), ia, real: b, ib, into: Split(at: c), ic, count: n) { ($0.0 / $1, $0.1 / $1) }
}

/// A complex vector divided by a real one.
@c
public func vDSP_zrvdivD(_ a: UnsafeRawPointer, _ ia: Int, _ b: UnsafePointer<Double>, _ ib: Int, _ c: UnsafeRawPointer,
                         _ ic: Int, _ n: UInt) {
    Split<Double>.map(Split(at: a), ia, real: b, ib, into: Split(at: c), ic, count: n) { ($0.0 / $1, $0.1 / $1) }
}

/// A complex vector times one complex value.
@c
public func vDSP_zvzsml(_ a: UnsafeRawPointer, _ ia: Int, _ b: UnsafeRawPointer, _ c: UnsafeRawPointer, _ ic: Int,
                        _ n: UInt) {
    let factor = Split<Float>(at: b)[0]
    Split<Float>.map(Split(at: a), ia, into: Split(at: c), ic, count: n) { Complex.multiply($0, factor) }
}

/// A complex vector times one complex value.
@c
public func vDSP_zvzsmlD(_ a: UnsafeRawPointer, _ ia: Int, _ b: UnsafeRawPointer, _ c: UnsafeRawPointer, _ ic: Int,
                         _ n: UInt) {
    let factor = Split<Double>(at: b)[0]
    Split<Double>.map(Split(at: a), ia, into: Split(at: c), ic, count: n) { Complex.multiply($0, factor) }
}

/// One complex value in every element.
@c
public func vDSP_zvfill(_ a: UnsafeRawPointer, _ c: UnsafeRawPointer, _ ic: Int, _ n: UInt) {
    let value = Split<Float>(at: a)[0]
    Split<Float>.map(Split(at: c), ic, into: Split(at: c), ic, count: n) { _ in value }
}

/// One complex value in every element.
@c
public func vDSP_zvfillD(_ a: UnsafeRawPointer, _ c: UnsafeRawPointer, _ ic: Int, _ n: UInt) {
    let value = Split<Double>(at: a)[0]
    Split<Double>.map(Split(at: c), ic, into: Split(at: c), ic, count: n) { _ in value }
}

/// The sum of the products of two complex vectors' elements.
@c
public func vDSP_zdotpr(_ a: UnsafeRawPointer, _ ia: Int, _ b: UnsafeRawPointer, _ ib: Int, _ c: UnsafeRawPointer,
                        _ n: UInt) {
    Split<Float>(at: c)[0] = Split<Float>.dot(Split(at: a), ia, Split(at: b), ib, count: n, conjugate: false)
}

/// The sum of the products of two complex vectors' elements.
@c
public func vDSP_zdotprD(_ a: UnsafeRawPointer, _ ia: Int, _ b: UnsafeRawPointer, _ ib: Int, _ c: UnsafeRawPointer,
                         _ n: UInt) {
    Split<Double>(at: c)[0] = Split<Double>.dot(Split(at: a), ia, Split(at: b), ib, count: n, conjugate: false)
}

// The dot product with the first vector conjugated.
/// The sum of the products of the first vector's conjugates and the second's elements.
@c
public func vDSP_zidotpr(_ a: UnsafeRawPointer, _ ia: Int, _ b: UnsafeRawPointer, _ ib: Int, _ c: UnsafeRawPointer,
                         _ n: UInt) {
    Split<Float>(at: c)[0] = Split<Float>.dot(Split(at: a), ia, Split(at: b), ib, count: n, conjugate: true)
}

/// The sum of the products of the first vector's conjugates and the second's elements.
@c
public func vDSP_zidotprD(_ a: UnsafeRawPointer, _ ia: Int, _ b: UnsafeRawPointer, _ ib: Int, _ c: UnsafeRawPointer,
                          _ n: UInt) {
    Split<Double>(at: c)[0] = Split<Double>.dot(Split(at: a), ia, Split(at: b), ib, count: n, conjugate: true)
}
