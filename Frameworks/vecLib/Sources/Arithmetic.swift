import vecLibPrivate

// vDSP's arithmetic on vectors, element by element. Where a function subtracts or divides two vectors, the first is
// taken from the second: vsub is B - A and vdiv is B / A.

/// The sums of two vectors' elements.
@c
public func vDSP_vadd(_ a: UnsafePointer<Float>, _ ia: Int, _ b: UnsafePointer<Float>, _ ib: Int,
                      _ c: UnsafeMutablePointer<Float>, _ ic: Int, _ n: UInt) {
    Strided.map(a, ia, b, ib, into: c, ic, count: n) { $0 + $1 }
}

/// The sums of two vectors' elements.
@c
public func vDSP_vaddD(_ a: UnsafePointer<Double>, _ ia: Int, _ b: UnsafePointer<Double>, _ ib: Int,
                       _ c: UnsafeMutablePointer<Double>, _ ic: Int, _ n: UInt) {
    Strided.map(a, ia, b, ib, into: c, ic, count: n) { $0 + $1 }
}

/// The second vector less the first.
@c
public func vDSP_vsub(_ b: UnsafePointer<Float>, _ ib: Int, _ a: UnsafePointer<Float>, _ ia: Int,
                      _ c: UnsafeMutablePointer<Float>, _ ic: Int, _ n: UInt) {
    Strided.map(b, ib, a, ia, into: c, ic, count: n) { $1 - $0 }
}

/// The second vector less the first.
@c
public func vDSP_vsubD(_ b: UnsafePointer<Double>, _ ib: Int, _ a: UnsafePointer<Double>, _ ia: Int,
                       _ c: UnsafeMutablePointer<Double>, _ ic: Int, _ n: UInt) {
    Strided.map(b, ib, a, ia, into: c, ic, count: n) { $1 - $0 }
}

/// The products of two vectors' elements.
@c
public func vDSP_vmul(_ a: UnsafePointer<Float>, _ ia: Int, _ b: UnsafePointer<Float>, _ ib: Int,
                      _ c: UnsafeMutablePointer<Float>, _ ic: Int, _ n: UInt) {
    Strided.map(a, ia, b, ib, into: c, ic, count: n) { $0 * $1 }
}

/// The products of two vectors' elements.
@c
public func vDSP_vmulD(_ a: UnsafePointer<Double>, _ ia: Int, _ b: UnsafePointer<Double>, _ ib: Int,
                       _ c: UnsafeMutablePointer<Double>, _ ic: Int, _ n: UInt) {
    Strided.map(a, ia, b, ib, into: c, ic, count: n) { $0 * $1 }
}

/// The second vector divided by the first.
@c
public func vDSP_vdiv(_ b: UnsafePointer<Float>, _ ib: Int, _ a: UnsafePointer<Float>, _ ia: Int,
                      _ c: UnsafeMutablePointer<Float>, _ ic: Int, _ n: UInt) {
    Strided.map(b, ib, a, ia, into: c, ic, count: n) { $1 / $0 }
}

/// The second vector divided by the first.
@c
public func vDSP_vdivD(_ b: UnsafePointer<Double>, _ ib: Int, _ a: UnsafePointer<Double>, _ ia: Int,
                       _ c: UnsafeMutablePointer<Double>, _ ic: Int, _ n: UInt) {
    Strided.map(b, ib, a, ia, into: c, ic, count: n) { $1 / $0 }
}

/// The greater of each pair of elements.
@c
public func vDSP_vmax(_ a: UnsafePointer<Float>, _ ia: Int, _ b: UnsafePointer<Float>, _ ib: Int,
                      _ c: UnsafeMutablePointer<Float>, _ ic: Int, _ n: UInt) {
    Strided.map(a, ia, b, ib, into: c, ic, count: n) { Element.greater($0, $1) }
}

/// The greater of each pair of elements.
@c
public func vDSP_vmaxD(_ a: UnsafePointer<Double>, _ ia: Int, _ b: UnsafePointer<Double>, _ ib: Int,
                       _ c: UnsafeMutablePointer<Double>, _ ic: Int, _ n: UInt) {
    Strided.map(a, ia, b, ib, into: c, ic, count: n) { Element.greater($0, $1) }
}

/// The lesser of each pair of elements.
@c
public func vDSP_vmin(_ a: UnsafePointer<Float>, _ ia: Int, _ b: UnsafePointer<Float>, _ ib: Int,
                      _ c: UnsafeMutablePointer<Float>, _ ic: Int, _ n: UInt) {
    Strided.map(a, ia, b, ib, into: c, ic, count: n) { Element.lesser($0, $1) }
}

/// The lesser of each pair of elements.
@c
public func vDSP_vminD(_ a: UnsafePointer<Double>, _ ia: Int, _ b: UnsafePointer<Double>, _ ib: Int,
                       _ c: UnsafeMutablePointer<Double>, _ ic: Int, _ n: UInt) {
    Strided.map(a, ia, b, ib, into: c, ic, count: n) { Element.lesser($0, $1) }
}

/// The greater magnitude of each pair of elements.
@c
public func vDSP_vmaxmg(_ a: UnsafePointer<Float>, _ ia: Int, _ b: UnsafePointer<Float>, _ ib: Int,
                        _ c: UnsafeMutablePointer<Float>, _ ic: Int, _ n: UInt) {
    Strided.map(a, ia, b, ib, into: c, ic, count: n) { Element.greater(abs($0), abs($1)) }
}

/// The greater magnitude of each pair of elements.
@c
public func vDSP_vmaxmgD(_ a: UnsafePointer<Double>, _ ia: Int, _ b: UnsafePointer<Double>, _ ib: Int,
                         _ c: UnsafeMutablePointer<Double>, _ ic: Int, _ n: UInt) {
    Strided.map(a, ia, b, ib, into: c, ic, count: n) { Element.greater(abs($0), abs($1)) }
}

/// The lesser magnitude of each pair of elements.
@c
public func vDSP_vminmg(_ a: UnsafePointer<Float>, _ ia: Int, _ b: UnsafePointer<Float>, _ ib: Int,
                        _ c: UnsafeMutablePointer<Float>, _ ic: Int, _ n: UInt) {
    Strided.map(a, ia, b, ib, into: c, ic, count: n) { Element.lesser(abs($0), abs($1)) }
}

/// The lesser magnitude of each pair of elements.
@c
public func vDSP_vminmgD(_ a: UnsafePointer<Double>, _ ia: Int, _ b: UnsafePointer<Double>, _ ib: Int,
                         _ c: UnsafeMutablePointer<Double>, _ ic: Int, _ n: UInt) {
    Strided.map(a, ia, b, ib, into: c, ic, count: n) { Element.lesser(abs($0), abs($1)) }
}

/// The distance from the origin of each pair of elements.
@c
public func vDSP_vdist(_ a: UnsafePointer<Float>, _ ia: Int, _ b: UnsafePointer<Float>, _ ib: Int,
                       _ c: UnsafeMutablePointer<Float>, _ ic: Int, _ n: UInt) {
    Strided.map(a, ia, b, ib, into: c, ic, count: n) { ($0 * $0 + $1 * $1).squareRoot() }
}

/// The distance from the origin of each pair of elements.
@c
public func vDSP_vdistD(_ a: UnsafePointer<Double>, _ ia: Int, _ b: UnsafePointer<Double>, _ ib: Int,
                        _ c: UnsafeMutablePointer<Double>, _ ic: Int, _ n: UInt) {
    Strided.map(a, ia, b, ib, into: c, ic, count: n) { ($0 * $0 + $1 * $1).squareRoot() }
}

/// A vector plus one value.
@c
public func vDSP_vsadd(_ a: UnsafePointer<Float>, _ ia: Int, _ b: UnsafePointer<Float>, _ c: UnsafeMutablePointer<Float>,
                       _ ic: Int, _ n: UInt) {
    let scalar = b.pointee
    Strided.map(a, ia, into: c, ic, count: n) { $0 + scalar }
}

/// A vector plus one value.
@c
public func vDSP_vsaddD(_ a: UnsafePointer<Double>, _ ia: Int, _ b: UnsafePointer<Double>,
                        _ c: UnsafeMutablePointer<Double>, _ ic: Int, _ n: UInt) {
    let scalar = b.pointee
    Strided.map(a, ia, into: c, ic, count: n) { $0 + scalar }
}

/// A vector times one value.
@c
public func vDSP_vsmul(_ a: UnsafePointer<Float>, _ ia: Int, _ b: UnsafePointer<Float>, _ c: UnsafeMutablePointer<Float>,
                       _ ic: Int, _ n: UInt) {
    let scalar = b.pointee
    Strided.map(a, ia, into: c, ic, count: n) { $0 * scalar }
}

/// A vector times one value.
@c
public func vDSP_vsmulD(_ a: UnsafePointer<Double>, _ ia: Int, _ b: UnsafePointer<Double>,
                        _ c: UnsafeMutablePointer<Double>, _ ic: Int, _ n: UInt) {
    let scalar = b.pointee
    Strided.map(a, ia, into: c, ic, count: n) { $0 * scalar }
}

/// A vector divided by one value.
@c
public func vDSP_vsdiv(_ a: UnsafePointer<Float>, _ ia: Int, _ b: UnsafePointer<Float>, _ c: UnsafeMutablePointer<Float>,
                       _ ic: Int, _ n: UInt) {
    let scalar = b.pointee
    Strided.map(a, ia, into: c, ic, count: n) { $0 / scalar }
}

/// A vector divided by one value.
@c
public func vDSP_vsdivD(_ a: UnsafePointer<Double>, _ ia: Int, _ b: UnsafePointer<Double>,
                        _ c: UnsafeMutablePointer<Double>, _ ic: Int, _ n: UInt) {
    let scalar = b.pointee
    Strided.map(a, ia, into: c, ic, count: n) { $0 / scalar }
}

/// A vector with nothing below a threshold.
@c
public func vDSP_vthr(_ a: UnsafePointer<Float>, _ ia: Int, _ b: UnsafePointer<Float>, _ c: UnsafeMutablePointer<Float>,
                      _ ic: Int, _ n: UInt) {
    let scalar = b.pointee
    Strided.map(a, ia, into: c, ic, count: n) { Element.greater($0, scalar) }
}

/// A vector with nothing below a threshold.
@c
public func vDSP_vthrD(_ a: UnsafePointer<Double>, _ ia: Int, _ b: UnsafePointer<Double>,
                       _ c: UnsafeMutablePointer<Double>, _ ic: Int, _ n: UInt) {
    let scalar = b.pointee
    Strided.map(a, ia, into: c, ic, count: n) { Element.greater($0, scalar) }
}

/// A vector with zero where it is below a threshold.
@c
public func vDSP_vthres(_ a: UnsafePointer<Float>, _ ia: Int, _ b: UnsafePointer<Float>, _ c: UnsafeMutablePointer<Float>,
                        _ ic: Int, _ n: UInt) {
    let scalar = b.pointee
    Strided.map(a, ia, into: c, ic, count: n) { $0 >= scalar ? $0 : 0 }
}

/// A vector with zero where it is below a threshold.
@c
public func vDSP_vthresD(_ a: UnsafePointer<Double>, _ ia: Int, _ b: UnsafePointer<Double>,
                         _ c: UnsafeMutablePointer<Double>, _ ic: Int, _ n: UInt) {
    let scalar = b.pointee
    Strided.map(a, ia, into: c, ic, count: n) { $0 >= scalar ? $0 : 0 }
}

// Here the scalar comes first, and is what gets divided.
/// One value divided by each element.
@c
public func vDSP_svdiv(_ a: UnsafePointer<Float>, _ b: UnsafePointer<Float>, _ ib: Int, _ c: UnsafeMutablePointer<Float>,
                       _ ic: Int, _ n: UInt) {
    let scalar = a.pointee
    Strided.map(b, ib, into: c, ic, count: n) { scalar / $0 }
}

/// One value divided by each element.
@c
public func vDSP_svdivD(_ a: UnsafePointer<Double>, _ b: UnsafePointer<Double>, _ ib: Int,
                        _ c: UnsafeMutablePointer<Double>, _ ic: Int, _ n: UInt) {
    let scalar = a.pointee
    Strided.map(b, ib, into: c, ic, count: n) { scalar / $0 }
}

/// The magnitudes of a vector's elements.
@c
public func vDSP_vabs(_ a: UnsafePointer<Float>, _ ia: Int, _ c: UnsafeMutablePointer<Float>, _ ic: Int, _ n: UInt) {
    Strided.map(a, ia, into: c, ic, count: n) { abs($0) }
}

/// The magnitudes of a vector's elements.
@c
public func vDSP_vabsD(_ a: UnsafePointer<Double>, _ ia: Int, _ c: UnsafeMutablePointer<Double>, _ ic: Int, _ n: UInt) {
    Strided.map(a, ia, into: c, ic, count: n) { abs($0) }
}

/// The magnitudes of a vector's elements, negated.
@c
public func vDSP_vnabs(_ a: UnsafePointer<Float>, _ ia: Int, _ c: UnsafeMutablePointer<Float>, _ ic: Int, _ n: UInt) {
    Strided.map(a, ia, into: c, ic, count: n) { -abs($0) }
}

/// The magnitudes of a vector's elements, negated.
@c
public func vDSP_vnabsD(_ a: UnsafePointer<Double>, _ ia: Int, _ c: UnsafeMutablePointer<Double>, _ ic: Int, _ n: UInt) {
    Strided.map(a, ia, into: c, ic, count: n) { -abs($0) }
}

/// A vector negated.
@c
public func vDSP_vneg(_ a: UnsafePointer<Float>, _ ia: Int, _ c: UnsafeMutablePointer<Float>, _ ic: Int, _ n: UInt) {
    Strided.map(a, ia, into: c, ic, count: n) { -$0 }
}

/// A vector negated.
@c
public func vDSP_vnegD(_ a: UnsafePointer<Double>, _ ia: Int, _ c: UnsafeMutablePointer<Double>, _ ic: Int, _ n: UInt) {
    Strided.map(a, ia, into: c, ic, count: n) { -$0 }
}

/// The squares of a vector's elements.
@c
public func vDSP_vsq(_ a: UnsafePointer<Float>, _ ia: Int, _ c: UnsafeMutablePointer<Float>, _ ic: Int, _ n: UInt) {
    Strided.map(a, ia, into: c, ic, count: n) { $0 * $0 }
}

/// The squares of a vector's elements.
@c
public func vDSP_vsqD(_ a: UnsafePointer<Double>, _ ia: Int, _ c: UnsafeMutablePointer<Double>, _ ic: Int, _ n: UInt) {
    Strided.map(a, ia, into: c, ic, count: n) { $0 * $0 }
}

/// Each element times its own magnitude.
@c
public func vDSP_vssq(_ a: UnsafePointer<Float>, _ ia: Int, _ c: UnsafeMutablePointer<Float>, _ ic: Int, _ n: UInt) {
    Strided.map(a, ia, into: c, ic, count: n) { Element.signedSquare($0) }
}

/// Each element times its own magnitude.
@c
public func vDSP_vssqD(_ a: UnsafePointer<Double>, _ ia: Int, _ c: UnsafeMutablePointer<Double>, _ ic: Int, _ n: UInt) {
    Strided.map(a, ia, into: c, ic, count: n) { Element.signedSquare($0) }
}

/// The part of each element after the point.
@c
public func vDSP_vfrac(_ a: UnsafePointer<Float>, _ ia: Int, _ c: UnsafeMutablePointer<Float>, _ ic: Int, _ n: UInt) {
    Strided.map(a, ia, into: c, ic, count: n) { $0 - $0.rounded(.towardZero) }
}

/// The part of each element after the point.
@c
public func vDSP_vfracD(_ a: UnsafePointer<Double>, _ ia: Int, _ c: UnsafeMutablePointer<Double>, _ ic: Int, _ n: UInt) {
    Strided.map(a, ia, into: c, ic, count: n) { $0 - $0.rounded(.towardZero) }
}


// MARK: - Several operations at once

/// A vector times one value, plus a vector.
@c
public func vDSP_vsma(_ a: UnsafePointer<Float>, _ ia: Int, _ b: UnsafePointer<Float>, _ c: UnsafePointer<Float>,
                      _ ic: Int, _ d: UnsafeMutablePointer<Float>, _ id: Int, _ n: UInt) {
    let scalar = b.pointee
    Strided.map(a, ia, c, ic, into: d, id, count: n) { $0 * scalar + $1 }
}

/// A vector times one value, plus a vector.
@c
public func vDSP_vsmaD(_ a: UnsafePointer<Double>, _ ia: Int, _ b: UnsafePointer<Double>, _ c: UnsafePointer<Double>,
                       _ ic: Int, _ d: UnsafeMutablePointer<Double>, _ id: Int, _ n: UInt) {
    let scalar = b.pointee
    Strided.map(a, ia, c, ic, into: d, id, count: n) { $0 * scalar + $1 }
}

/// A vector times one value, less a vector.
@c
public func vDSP_vsmsb(_ a: UnsafePointer<Float>, _ ia: Int, _ b: UnsafePointer<Float>, _ c: UnsafePointer<Float>,
                       _ ic: Int, _ d: UnsafeMutablePointer<Float>, _ id: Int, _ n: UInt) {
    let scalar = b.pointee
    Strided.map(a, ia, c, ic, into: d, id, count: n) { $0 * scalar - $1 }
}

/// A vector times one value, less a vector.
@c
public func vDSP_vsmsbD(_ a: UnsafePointer<Double>, _ ia: Int, _ b: UnsafePointer<Double>, _ c: UnsafePointer<Double>,
                        _ ic: Int, _ d: UnsafeMutablePointer<Double>, _ id: Int, _ n: UInt) {
    let scalar = b.pointee
    Strided.map(a, ia, c, ic, into: d, id, count: n) { $0 * scalar - $1 }
}

/// The product of two vectors plus a third.
@c
public func vDSP_vma(_ a: UnsafePointer<Float>, _ ia: Int, _ b: UnsafePointer<Float>, _ ib: Int, _ c: UnsafePointer<Float>,
                     _ ic: Int, _ d: UnsafeMutablePointer<Float>, _ id: Int, _ n: UInt) {
    Strided.map(a, ia, b, ib, c, ic, into: d, id, count: n) { $0 * $1 + $2 }
}

/// The product of two vectors plus a third.
@c
public func vDSP_vmaD(_ a: UnsafePointer<Double>, _ ia: Int, _ b: UnsafePointer<Double>, _ ib: Int,
                      _ c: UnsafePointer<Double>, _ ic: Int, _ d: UnsafeMutablePointer<Double>, _ id: Int, _ n: UInt) {
    Strided.map(a, ia, b, ib, c, ic, into: d, id, count: n) { $0 * $1 + $2 }
}

/// The sum of two vectors times a third.
@c
public func vDSP_vam(_ a: UnsafePointer<Float>, _ ia: Int, _ b: UnsafePointer<Float>, _ ib: Int, _ c: UnsafePointer<Float>,
                     _ ic: Int, _ d: UnsafeMutablePointer<Float>, _ id: Int, _ n: UInt) {
    Strided.map(a, ia, b, ib, c, ic, into: d, id, count: n) { ($0 + $1) * $2 }
}

/// The sum of two vectors times a third.
@c
public func vDSP_vamD(_ a: UnsafePointer<Double>, _ ia: Int, _ b: UnsafePointer<Double>, _ ib: Int,
                      _ c: UnsafePointer<Double>, _ ic: Int, _ d: UnsafeMutablePointer<Double>, _ idd: Int, _ n: UInt) {
    Strided.map(a, ia, b, ib, c, ic, into: d, idd, count: n) { ($0 + $1) * $2 }
}

/// The product of two vectors less a third.
@c
public func vDSP_vmsb(_ a: UnsafePointer<Float>, _ ia: Int, _ b: UnsafePointer<Float>, _ ib: Int,
                      _ c: UnsafePointer<Float>, _ ic: Int, _ d: UnsafeMutablePointer<Float>, _ id: Int, _ n: UInt) {
    Strided.map(a, ia, b, ib, c, ic, into: d, id, count: n) { $0 * $1 - $2 }
}

/// The product of two vectors less a third.
@c
public func vDSP_vmsbD(_ a: UnsafePointer<Double>, _ ia: Int, _ b: UnsafePointer<Double>, _ ib: Int,
                       _ c: UnsafePointer<Double>, _ ic: Int, _ d: UnsafeMutablePointer<Double>, _ id: Int, _ n: UInt) {
    Strided.map(a, ia, b, ib, c, ic, into: d, id, count: n) { $0 * $1 - $2 }
}

/// The first vector less the second, times a third.
@c
public func vDSP_vsbm(_ a: UnsafePointer<Float>, _ ia: Int, _ b: UnsafePointer<Float>, _ ib: Int,
                      _ c: UnsafePointer<Float>, _ ic: Int, _ d: UnsafeMutablePointer<Float>, _ id: Int, _ n: UInt) {
    Strided.map(a, ia, b, ib, c, ic, into: d, id, count: n) { ($0 - $1) * $2 }
}

/// The first vector less the second, times a third.
@c
public func vDSP_vsbmD(_ a: UnsafePointer<Double>, _ ia: Int, _ b: UnsafePointer<Double>, _ ib: Int,
                       _ c: UnsafePointer<Double>, _ ic: Int, _ d: UnsafeMutablePointer<Double>, _ id: Int, _ n: UInt) {
    Strided.map(a, ia, b, ib, c, ic, into: d, id, count: n) { ($0 - $1) * $2 }
}

/// The sum of two vectors times one value.
@c
public func vDSP_vasm(_ a: UnsafePointer<Float>, _ ia: Int, _ b: UnsafePointer<Float>, _ ib: Int,
                      _ c: UnsafePointer<Float>, _ d: UnsafeMutablePointer<Float>, _ id: Int, _ n: UInt) {
    let scalar = c.pointee
    Strided.map(a, ia, b, ib, into: d, id, count: n) { ($0 + $1) * scalar }
}

/// The sum of two vectors times one value.
@c
public func vDSP_vasmD(_ a: UnsafePointer<Double>, _ ia: Int, _ b: UnsafePointer<Double>, _ ib: Int,
                       _ c: UnsafePointer<Double>, _ d: UnsafeMutablePointer<Double>, _ id: Int, _ n: UInt) {
    let scalar = c.pointee
    Strided.map(a, ia, b, ib, into: d, id, count: n) { ($0 + $1) * scalar }
}

/// The product of two vectors plus one value.
@c
public func vDSP_vmsa(_ a: UnsafePointer<Float>, _ ia: Int, _ b: UnsafePointer<Float>, _ ib: Int,
                      _ c: UnsafePointer<Float>, _ d: UnsafeMutablePointer<Float>, _ id: Int, _ n: UInt) {
    let scalar = c.pointee
    Strided.map(a, ia, b, ib, into: d, id, count: n) { $0 * $1 + scalar }
}

/// The product of two vectors plus one value.
@c
public func vDSP_vmsaD(_ a: UnsafePointer<Double>, _ ia: Int, _ b: UnsafePointer<Double>, _ ib: Int,
                       _ c: UnsafePointer<Double>, _ d: UnsafeMutablePointer<Double>, _ id: Int, _ n: UInt) {
    let scalar = c.pointee
    Strided.map(a, ia, b, ib, into: d, id, count: n) { $0 * $1 + scalar }
}

/// The first vector less the second, times one value.
@c
public func vDSP_vsbsm(_ a: UnsafePointer<Float>, _ ia: Int, _ b: UnsafePointer<Float>, _ ib: Int,
                       _ c: UnsafePointer<Float>, _ d: UnsafeMutablePointer<Float>, _ id: Int, _ n: UInt) {
    let scalar = c.pointee
    Strided.map(a, ia, b, ib, into: d, id, count: n) { ($0 - $1) * scalar }
}

/// The first vector less the second, times one value.
@c
public func vDSP_vsbsmD(_ a: UnsafePointer<Double>, _ ia: Int, _ b: UnsafePointer<Double>, _ ib: Int,
                        _ c: UnsafePointer<Double>, _ d: UnsafeMutablePointer<Double>, _ id: Int, _ n: UInt) {
    let scalar = c.pointee
    Strided.map(a, ia, b, ib, into: d, id, count: n) { ($0 - $1) * scalar }
}

/// From one vector toward another by one weight.
@c
public func vDSP_vintb(_ a: UnsafePointer<Float>, _ ia: Int, _ b: UnsafePointer<Float>, _ ib: Int,
                       _ c: UnsafePointer<Float>, _ d: UnsafeMutablePointer<Float>, _ id: Int, _ n: UInt) {
    let weight = c.pointee
    Strided.map(a, ia, b, ib, into: d, id, count: n) { $0 + ($1 - $0) * weight }
}

/// From one vector toward another by one weight.
@c
public func vDSP_vintbD(_ a: UnsafePointer<Double>, _ ia: Int, _ b: UnsafePointer<Double>, _ ib: Int,
                        _ c: UnsafePointer<Double>, _ d: UnsafeMutablePointer<Double>, _ id: Int, _ n: UInt) {
    let weight = c.pointee
    Strided.map(a, ia, b, ib, into: d, id, count: n) { $0 + ($1 - $0) * weight }
}

/// A vector times one value plus another.
@c
public func vDSP_vsmsa(_ a: UnsafePointer<Float>, _ ia: Int, _ b: UnsafePointer<Float>, _ c: UnsafePointer<Float>,
                       _ d: UnsafeMutablePointer<Float>, _ id: Int, _ n: UInt) {
    let scale = b.pointee, offset = c.pointee
    Strided.map(a, ia, into: d, id, count: n) { $0 * scale + offset }
}

/// A vector times one value plus another.
@c
public func vDSP_vsmsaD(_ a: UnsafePointer<Double>, _ ia: Int, _ b: UnsafePointer<Double>, _ c: UnsafePointer<Double>,
                        _ d: UnsafeMutablePointer<Double>, _ id: Int, _ n: UInt) {
    let scale = b.pointee, offset = c.pointee
    Strided.map(a, ia, into: d, id, count: n) { $0 * scale + offset }
}

/// Two vectors, each times a value of its own, added.
@c
public func vDSP_vsmsma(_ a: UnsafePointer<Float>, _ ia: Int, _ b: UnsafePointer<Float>, _ c: UnsafePointer<Float>,
                        _ ic: Int, _ d: UnsafePointer<Float>, _ e: UnsafeMutablePointer<Float>, _ ie: Int, _ n: UInt) {
    let first = b.pointee, second = d.pointee
    Strided.map(a, ia, c, ic, into: e, ie, count: n) { $0 * first + $1 * second }
}

/// Two vectors, each times a value of its own, added.
@c
public func vDSP_vsmsmaD(_ a: UnsafePointer<Double>, _ ia: Int, _ b: UnsafePointer<Double>, _ c: UnsafePointer<Double>,
                         _ ic: Int, _ d: UnsafePointer<Double>, _ e: UnsafeMutablePointer<Double>, _ ie: Int, _ n: UInt) {
    let first = b.pointee, second = d.pointee
    Strided.map(a, ia, c, ic, into: e, ie, count: n) { $0 * first + $1 * second }
}

/// The sum of two vectors times the sum of two more.
@c
public func vDSP_vaam(_ a: UnsafePointer<Float>, _ ia: Int, _ b: UnsafePointer<Float>, _ ib: Int,
                      _ c: UnsafePointer<Float>, _ ic: Int, _ d: UnsafePointer<Float>, _ id: Int,
                      _ e: UnsafeMutablePointer<Float>, _ ie: Int, _ n: UInt) {
    Strided.map(a, ia, b, ib, c, ic, d, id, into: e, ie, count: n) { ($0 + $1) * ($2 + $3) }
}

/// The sum of two vectors times the sum of two more.
@c
public func vDSP_vaamD(_ a: UnsafePointer<Double>, _ ia: Int, _ b: UnsafePointer<Double>, _ ib: Int,
                       _ c: UnsafePointer<Double>, _ ic: Int, _ d: UnsafePointer<Double>, _ id: Int,
                       _ e: UnsafeMutablePointer<Double>, _ ie: Int, _ n: UInt) {
    Strided.map(a, ia, b, ib, c, ic, d, id, into: e, ie, count: n) { ($0 + $1) * ($2 + $3) }
}

/// The sum of two vectors times the difference of two more.
@c
public func vDSP_vasbm(_ a: UnsafePointer<Float>, _ ia: Int, _ b: UnsafePointer<Float>, _ ib: Int,
                       _ c: UnsafePointer<Float>, _ ic: Int, _ d: UnsafePointer<Float>, _ id: Int,
                       _ e: UnsafeMutablePointer<Float>, _ ie: Int, _ n: UInt) {
    Strided.map(a, ia, b, ib, c, ic, d, id, into: e, ie, count: n) { ($0 + $1) * ($2 - $3) }
}

/// The sum of two vectors times the difference of two more.
@c
public func vDSP_vasbmD(_ a: UnsafePointer<Double>, _ ia: Int, _ b: UnsafePointer<Double>, _ ib: Int,
                        _ c: UnsafePointer<Double>, _ ic: Int, _ d: UnsafePointer<Double>, _ id: Int,
                        _ e: UnsafeMutablePointer<Double>, _ ie: Int, _ n: UInt) {
    Strided.map(a, ia, b, ib, c, ic, d, id, into: e, ie, count: n) { ($0 + $1) * ($2 - $3) }
}

/// The product of two vectors plus the product of two more.
@c
public func vDSP_vmma(_ a: UnsafePointer<Float>, _ ia: Int, _ b: UnsafePointer<Float>, _ ib: Int,
                      _ c: UnsafePointer<Float>, _ ic: Int, _ d: UnsafePointer<Float>, _ id: Int,
                      _ e: UnsafeMutablePointer<Float>, _ ie: Int, _ n: UInt) {
    Strided.map(a, ia, b, ib, c, ic, d, id, into: e, ie, count: n) { $0 * $1 + $2 * $3 }
}

/// The product of two vectors plus the product of two more.
@c
public func vDSP_vmmaD(_ a: UnsafePointer<Double>, _ ia: Int, _ b: UnsafePointer<Double>, _ ib: Int,
                       _ c: UnsafePointer<Double>, _ ic: Int, _ d: UnsafePointer<Double>, _ id: Int,
                       _ e: UnsafeMutablePointer<Double>, _ ie: Int, _ n: UInt) {
    Strided.map(a, ia, b, ib, c, ic, d, id, into: e, ie, count: n) { $0 * $1 + $2 * $3 }
}

/// The product of two vectors less the product of two more.
@c
public func vDSP_vmmsb(_ a: UnsafePointer<Float>, _ ia: Int, _ b: UnsafePointer<Float>, _ ib: Int,
                       _ c: UnsafePointer<Float>, _ ic: Int, _ d: UnsafePointer<Float>, _ id: Int,
                       _ e: UnsafeMutablePointer<Float>, _ ie: Int, _ n: UInt) {
    Strided.map(a, ia, b, ib, c, ic, d, id, into: e, ie, count: n) { $0 * $1 - $2 * $3 }
}

/// The product of two vectors less the product of two more.
@c
public func vDSP_vmmsbD(_ a: UnsafePointer<Double>, _ ia: Int, _ b: UnsafePointer<Double>, _ ib: Int,
                        _ c: UnsafePointer<Double>, _ ic: Int, _ d: UnsafePointer<Double>, _ id: Int,
                        _ e: UnsafeMutablePointer<Double>, _ ie: Int, _ n: UInt) {
    Strided.map(a, ia, b, ib, c, ic, d, id, into: e, ie, count: n) { $0 * $1 - $2 * $3 }
}

/// The difference of two vectors times the difference of two more.
@c
public func vDSP_vsbsbm(_ a: UnsafePointer<Float>, _ ia: Int, _ b: UnsafePointer<Float>, _ ib: Int,
                        _ c: UnsafePointer<Float>, _ ic: Int, _ d: UnsafePointer<Float>, _ id: Int,
                        _ e: UnsafeMutablePointer<Float>, _ ie: Int, _ n: UInt) {
    Strided.map(a, ia, b, ib, c, ic, d, id, into: e, ie, count: n) { ($0 - $1) * ($2 - $3) }
}

/// The difference of two vectors times the difference of two more.
@c
public func vDSP_vsbsbmD(_ a: UnsafePointer<Double>, _ ia: Int, _ b: UnsafePointer<Double>, _ ib: Int,
                         _ c: UnsafePointer<Double>, _ ic: Int, _ d: UnsafePointer<Double>, _ id: Int,
                         _ e: UnsafeMutablePointer<Double>, _ ie: Int, _ n: UInt) {
    Strided.map(a, ia, b, ib, c, ic, d, id, into: e, ie, count: n) { ($0 - $1) * ($2 - $3) }
}

/// The distance between two points, their coordinates in four vectors.
@c
public func vDSP_vpythg(_ a: UnsafePointer<Float>, _ ia: Int, _ b: UnsafePointer<Float>, _ ib: Int,
                        _ c: UnsafePointer<Float>, _ ic: Int, _ d: UnsafePointer<Float>, _ id: Int,
                        _ e: UnsafeMutablePointer<Float>, _ ie: Int, _ n: UInt) {
    Strided.map(a, ia, b, ib, c, ic, d, id, into: e, ie,
        count: n) { (($0 - $2) * ($0 - $2) + ($1 - $3) * ($1 - $3)).squareRoot() }
}

/// The distance between two points, their coordinates in four vectors.
@c
public func vDSP_vpythgD(_ a: UnsafePointer<Double>, _ ia: Int, _ b: UnsafePointer<Double>, _ ib: Int,
                         _ c: UnsafePointer<Double>, _ ic: Int, _ d: UnsafePointer<Double>, _ id: Int,
                         _ e: UnsafeMutablePointer<Double>, _ ie: Int, _ n: UInt) {
    Strided.map(a, ia, b, ib, c, ic, d, id, into: e, ie,
        count: n) { (($0 - $2) * ($0 - $2) + ($1 - $3) * ($1 - $3)).squareRoot() }
}

/// The sums and the differences of two vectors' elements.
@c
public func vDSP_vaddsub(_ i0: UnsafePointer<Float>, _ i0S: Int, _ i1: UnsafePointer<Float>, _ i1S: Int,
                         _ o0: UnsafeMutablePointer<Float>, _ o0S: Int, _ o1: UnsafeMutablePointer<Float>, _ o1S: Int,
                         _ n: UInt) {
    Vector.sumAndDifference(i0, i0S, i1, i1S, sum: o0, o0S, difference: o1, o1S, count: n)
}

/// The sums and the differences of two vectors' elements.
@c
public func vDSP_vaddsubD(_ i0: UnsafePointer<Double>, _ i0S: Int, _ i1: UnsafePointer<Double>, _ i1S: Int,
                          _ o0: UnsafeMutablePointer<Double>, _ o0S: Int, _ o1: UnsafeMutablePointer<Double>, _ o1S: Int,
                          _ n: UInt) {
    Vector.sumAndDifference(i0, i0S, i1, i1S, sum: o0, o0S, difference: o1, o1S, count: n)
}

// A running average: the output held the average of so many values and takes one more in.
/// Takes one more value into a running average of so many.
@c
public func vDSP_vavlin(_ a: UnsafePointer<Float>, _ ia: Int, _ b: UnsafePointer<Float>, _ c: UnsafeMutablePointer<Float>,
                        _ ic: Int, _ n: UInt) {
    let held = b.pointee
    Strided.map(a, ia, UnsafePointer(c), ic, into: c, ic, count: n) { ($1 * held + $0) / (held + 1) }
}

/// Takes one more value into a running average of so many.
@c
public func vDSP_vavlinD(_ a: UnsafePointer<Double>, _ ia: Int, _ b: UnsafePointer<Double>,
                         _ c: UnsafeMutablePointer<Double>, _ ic: Int, _ n: UInt) {
    let held = b.pointee
    Strided.map(a, ia, UnsafePointer(c), ic, into: c, ic, count: n) { ($1 * held + $0) / (held + 1) }
}


// MARK: - Limits

/// A vector kept between two bounds.
@c
public func vDSP_vclip(_ a: UnsafePointer<Float>, _ ia: Int, _ b: UnsafePointer<Float>, _ c: UnsafePointer<Float>,
                       _ d: UnsafeMutablePointer<Float>, _ id: Int, _ n: UInt) {
    let low = b.pointee, high = c.pointee, unit = ia == 1 && id == 1
    Strided.map(a, ia, into: d, id, count: n) { Element.clip($0, low: low, high: high, unitStrides: unit) }
}

/// A vector kept between two bounds.
@c
public func vDSP_vclipD(_ a: UnsafePointer<Double>, _ ia: Int, _ b: UnsafePointer<Double>, _ c: UnsafePointer<Double>,
                        _ d: UnsafeMutablePointer<Double>, _ id: Int, _ n: UInt) {
    let low = b.pointee, high = c.pointee, unit = ia == 1 && id == 1
    Strided.map(a, ia, into: d, id, count: n) { Element.clip($0, low: low, high: high, unitStrides: unit) }
}

/// A vector kept out of the gap between two bounds.
@c
public func vDSP_viclip(_ a: UnsafePointer<Float>, _ ia: Int, _ b: UnsafePointer<Float>, _ c: UnsafePointer<Float>,
                        _ d: UnsafeMutablePointer<Float>, _ id: Int, _ n: UInt) {
    let low = b.pointee, high = c.pointee
    Strided.map(a, ia, into: d, id, count: n) { Element.invertedClip($0, low: low, high: high) }
}

/// A vector kept out of the gap between two bounds.
@c
public func vDSP_viclipD(_ a: UnsafePointer<Double>, _ ia: Int, _ b: UnsafePointer<Double>, _ c: UnsafePointer<Double>,
                         _ d: UnsafeMutablePointer<Double>, _ id: Int, _ n: UInt) {
    let low = b.pointee, high = c.pointee
    Strided.map(a, ia, into: d, id, count: n) { Element.invertedClip($0, low: low, high: high) }
}

/// A vector kept between two bounds, with how many elements each bound cut.
@c
public func vDSP_vclipc(_ a: UnsafePointer<Float>, _ ia: Int, _ b: UnsafePointer<Float>, _ c: UnsafePointer<Float>,
                        _ d: UnsafeMutablePointer<Float>, _ id: Int, _ n: UInt, _ nLow: UnsafeMutablePointer<UInt>,
                        _ nHigh: UnsafeMutablePointer<UInt>) {
    (nLow.pointee, nHigh.pointee) = Vector.clipCounting(a, ia, low: b.pointee, high: c.pointee, into: d, id, count: n)
}

/// A vector kept between two bounds, with how many elements each bound cut.
@c
public func vDSP_vclipcD(_ a: UnsafePointer<Double>, _ ia: Int, _ b: UnsafePointer<Double>, _ c: UnsafePointer<Double>,
                         _ d: UnsafeMutablePointer<Double>, _ id: Int, _ n: UInt, _ nLow: UnsafeMutablePointer<UInt>,
                         _ nHigh: UnsafeMutablePointer<UInt>) {
    (nLow.pointee, nHigh.pointee) = Vector.clipCounting(a, ia, low: b.pointee, high: c.pointee, into: d, id, count: n)
}

/// One size, with the sign each element has against a limit.
@c
public func vDSP_vlim(_ a: UnsafePointer<Float>, _ ia: Int, _ b: UnsafePointer<Float>, _ c: UnsafePointer<Float>,
                      _ d: UnsafeMutablePointer<Float>, _ id: Int, _ n: UInt) {
    let limit = b.pointee, size = c.pointee
    Strided.map(a, ia, into: d, id, count: n) { $0 >= limit ? size : -size }
}

/// One size, with the sign each element has against a limit.
@c
public func vDSP_vlimD(_ a: UnsafePointer<Double>, _ ia: Int, _ b: UnsafePointer<Double>, _ c: UnsafePointer<Double>,
                       _ d: UnsafeMutablePointer<Double>, _ id: Int, _ n: UInt) {
    let limit = b.pointee, size = c.pointee
    Strided.map(a, ia, into: d, id, count: n) { $0 >= limit ? size : -size }
}

/// One size, with the sign each element has against a threshold.
@c
public func vDSP_vthrsc(_ a: UnsafePointer<Float>, _ ia: Int, _ b: UnsafePointer<Float>, _ c: UnsafePointer<Float>,
                        _ d: UnsafeMutablePointer<Float>, _ id: Int, _ n: UInt) {
    let limit = b.pointee, size = c.pointee
    Strided.map(a, ia, into: d, id, count: n) { $0 >= limit ? size : -size }
}

/// One size, with the sign each element has against a threshold.
@c
public func vDSP_vthrscD(_ a: UnsafePointer<Double>, _ ia: Int, _ b: UnsafePointer<Double>, _ c: UnsafePointer<Double>,
                         _ d: UnsafeMutablePointer<Double>, _ id: Int, _ n: UInt) {
    let limit = b.pointee, size = c.pointee
    Strided.map(a, ia, into: d, id, count: n) { $0 >= limit ? size : -size }
}


// MARK: - Whole numbers

// Cut toward zero, or rounded to the nearest with halves to even.

/// Elements cut to 8-bit whole numbers.
@c
public func vDSP_vfix8(_ a: UnsafePointer<Float>, _ ia: Int, _ c: UnsafeMutablePointer<Int8>, _ ic: Int, _ n: UInt) {
    Strided.map(a, ia, into: c, ic, count: n) { Element.integer($0, rounded: false, as: Int8.self) }
}

/// Elements cut to 8-bit whole numbers.
@c
public func vDSP_vfix8D(_ a: UnsafePointer<Double>, _ ia: Int, _ c: UnsafeMutablePointer<Int8>, _ ic: Int, _ n: UInt) {
    Strided.map(a, ia, into: c, ic, count: n) { Element.integer($0, rounded: false, as: Int8.self) }
}

/// Elements cut to 16-bit whole numbers.
@c
public func vDSP_vfix16(_ a: UnsafePointer<Float>, _ ia: Int, _ c: UnsafeMutablePointer<Int16>, _ ic: Int, _ n: UInt) {
    Strided.map(a, ia, into: c, ic, count: n) { Element.integer($0, rounded: false, as: Int16.self) }
}

/// Elements cut to 16-bit whole numbers.
@c
public func vDSP_vfix16D(_ a: UnsafePointer<Double>, _ ia: Int, _ c: UnsafeMutablePointer<Int16>, _ ic: Int, _ n: UInt) {
    Strided.map(a, ia, into: c, ic, count: n) { Element.integer($0, rounded: false, as: Int16.self) }
}

/// Elements cut to 32-bit whole numbers.
@c
public func vDSP_vfix32(_ a: UnsafePointer<Float>, _ ia: Int, _ c: UnsafeMutablePointer<Int32>, _ ic: Int, _ n: UInt) {
    Strided.map(a, ia, into: c, ic, count: n) { Element.integer($0, rounded: false, as: Int32.self) }
}

/// Elements cut to 32-bit whole numbers.
@c
public func vDSP_vfix32D(_ a: UnsafePointer<Double>, _ ia: Int, _ c: UnsafeMutablePointer<Int32>, _ ic: Int, _ n: UInt) {
    Strided.map(a, ia, into: c, ic, count: n) { Element.integer($0, rounded: false, as: Int32.self) }
}

/// Elements cut to 8-bit whole numbers without a sign.
@c
public func vDSP_vfixu8(_ a: UnsafePointer<Float>, _ ia: Int, _ c: UnsafeMutablePointer<UInt8>, _ ic: Int, _ n: UInt) {
    Strided.map(a, ia, into: c, ic, count: n) { Element.integer($0, rounded: false, as: UInt8.self) }
}

/// Elements cut to 8-bit whole numbers without a sign.
@c
public func vDSP_vfixu8D(_ a: UnsafePointer<Double>, _ ia: Int, _ c: UnsafeMutablePointer<UInt8>, _ ic: Int, _ n: UInt) {
    Strided.map(a, ia, into: c, ic, count: n) { Element.integer($0, rounded: false, as: UInt8.self) }
}

/// Elements cut to 16-bit whole numbers without a sign.
@c
public func vDSP_vfixu16(_ a: UnsafePointer<Float>, _ ia: Int, _ c: UnsafeMutablePointer<UInt16>, _ ic: Int, _ n: UInt) {
    Strided.map(a, ia, into: c, ic, count: n) { Element.integer($0, rounded: false, as: UInt16.self) }
}

/// Elements cut to 16-bit whole numbers without a sign.
@c
public func vDSP_vfixu16D(_ a: UnsafePointer<Double>, _ ia: Int, _ c: UnsafeMutablePointer<UInt16>, _ ic: Int, _ n: UInt) {
    Strided.map(a, ia, into: c, ic, count: n) { Element.integer($0, rounded: false, as: UInt16.self) }
}

/// Elements cut to 32-bit whole numbers without a sign.
@c
public func vDSP_vfixu32(_ a: UnsafePointer<Float>, _ ia: Int, _ c: UnsafeMutablePointer<UInt32>, _ ic: Int, _ n: UInt) {
    Strided.map(a, ia, into: c, ic, count: n) { Element.integer($0, rounded: false, as: UInt32.self) }
}

/// Elements cut to 32-bit whole numbers without a sign.
@c
public func vDSP_vfixu32D(_ a: UnsafePointer<Double>, _ ia: Int, _ c: UnsafeMutablePointer<UInt32>, _ ic: Int, _ n: UInt) {
    Strided.map(a, ia, into: c, ic, count: n) { Element.integer($0, rounded: false, as: UInt32.self) }
}

/// Elements rounded to 8-bit whole numbers.
@c
public func vDSP_vfixr8(_ a: UnsafePointer<Float>, _ ia: Int, _ c: UnsafeMutablePointer<Int8>, _ ic: Int, _ n: UInt) {
    Strided.map(a, ia, into: c, ic, count: n) { Element.integer($0, rounded: true, as: Int8.self) }
}

/// Elements rounded to 8-bit whole numbers.
@c
public func vDSP_vfixr8D(_ a: UnsafePointer<Double>, _ ia: Int, _ c: UnsafeMutablePointer<Int8>, _ ic: Int, _ n: UInt) {
    Strided.map(a, ia, into: c, ic, count: n) { Element.integer($0, rounded: true, as: Int8.self) }
}

/// Elements rounded to 16-bit whole numbers.
@c
public func vDSP_vfixr16(_ a: UnsafePointer<Float>, _ ia: Int, _ c: UnsafeMutablePointer<Int16>, _ ic: Int, _ n: UInt) {
    Strided.map(a, ia, into: c, ic, count: n) { Element.integer($0, rounded: true, as: Int16.self) }
}

/// Elements rounded to 16-bit whole numbers.
@c
public func vDSP_vfixr16D(_ a: UnsafePointer<Double>, _ ia: Int, _ c: UnsafeMutablePointer<Int16>, _ ic: Int, _ n: UInt) {
    Strided.map(a, ia, into: c, ic, count: n) { Element.integer($0, rounded: true, as: Int16.self) }
}

/// Elements rounded to 32-bit whole numbers.
@c
public func vDSP_vfixr32(_ a: UnsafePointer<Float>, _ ia: Int, _ c: UnsafeMutablePointer<Int32>, _ ic: Int, _ n: UInt) {
    Strided.map(a, ia, into: c, ic, count: n) { Element.integer($0, rounded: true, as: Int32.self) }
}

/// Elements rounded to 32-bit whole numbers.
@c
public func vDSP_vfixr32D(_ a: UnsafePointer<Double>, _ ia: Int, _ c: UnsafeMutablePointer<Int32>, _ ic: Int, _ n: UInt) {
    Strided.map(a, ia, into: c, ic, count: n) { Element.integer($0, rounded: true, as: Int32.self) }
}

/// Elements rounded to 8-bit whole numbers without a sign.
@c
public func vDSP_vfixru8(_ a: UnsafePointer<Float>, _ ia: Int, _ c: UnsafeMutablePointer<UInt8>, _ ic: Int, _ n: UInt) {
    Strided.map(a, ia, into: c, ic, count: n) { Element.integer($0, rounded: true, as: UInt8.self) }
}

/// Elements rounded to 8-bit whole numbers without a sign.
@c
public func vDSP_vfixru8D(_ a: UnsafePointer<Double>, _ ia: Int, _ c: UnsafeMutablePointer<UInt8>, _ ic: Int, _ n: UInt) {
    Strided.map(a, ia, into: c, ic, count: n) { Element.integer($0, rounded: true, as: UInt8.self) }
}

/// Elements rounded to 16-bit whole numbers without a sign.
@c
public func vDSP_vfixru16(_ a: UnsafePointer<Float>, _ ia: Int, _ c: UnsafeMutablePointer<UInt16>, _ ic: Int, _ n: UInt) {
    Strided.map(a, ia, into: c, ic, count: n) { Element.integer($0, rounded: true, as: UInt16.self) }
}

/// Elements rounded to 16-bit whole numbers without a sign.
@c
public func vDSP_vfixru16D(_ a: UnsafePointer<Double>, _ ia: Int, _ c: UnsafeMutablePointer<UInt16>, _ ic: Int, _ n: UInt) {
    Strided.map(a, ia, into: c, ic, count: n) { Element.integer($0, rounded: true, as: UInt16.self) }
}

/// Elements rounded to 32-bit whole numbers without a sign.
@c
public func vDSP_vfixru32(_ a: UnsafePointer<Float>, _ ia: Int, _ c: UnsafeMutablePointer<UInt32>, _ ic: Int, _ n: UInt) {
    Strided.map(a, ia, into: c, ic, count: n) { Element.integer($0, rounded: true, as: UInt32.self) }
}

/// Elements rounded to 32-bit whole numbers without a sign.
@c
public func vDSP_vfixru32D(_ a: UnsafePointer<Double>, _ ia: Int, _ c: UnsafeMutablePointer<UInt32>, _ ic: Int, _ n: UInt) {
    Strided.map(a, ia, into: c, ic, count: n) { Element.integer($0, rounded: true, as: UInt32.self) }
}

/// 8-bit whole numbers as floating point.
@c
public func vDSP_vflt8(_ a: UnsafePointer<Int8>, _ ia: Int, _ c: UnsafeMutablePointer<Float>, _ ic: Int, _ n: UInt) {
    Strided.map(a, ia, into: c, ic, count: n) { Float($0) }
}

/// 8-bit whole numbers as floating point.
@c
public func vDSP_vflt8D(_ a: UnsafePointer<Int8>, _ ia: Int, _ c: UnsafeMutablePointer<Double>, _ ic: Int, _ n: UInt) {
    Strided.map(a, ia, into: c, ic, count: n) { Double($0) }
}

/// 16-bit whole numbers as floating point.
@c
public func vDSP_vflt16(_ a: UnsafePointer<Int16>, _ ia: Int, _ c: UnsafeMutablePointer<Float>, _ ic: Int, _ n: UInt) {
    Strided.map(a, ia, into: c, ic, count: n) { Float($0) }
}

/// 16-bit whole numbers as floating point.
@c
public func vDSP_vflt16D(_ a: UnsafePointer<Int16>, _ ia: Int, _ c: UnsafeMutablePointer<Double>, _ ic: Int, _ n: UInt) {
    Strided.map(a, ia, into: c, ic, count: n) { Double($0) }
}

/// 32-bit whole numbers as floating point.
@c
public func vDSP_vflt32(_ a: UnsafePointer<Int32>, _ ia: Int, _ c: UnsafeMutablePointer<Float>, _ ic: Int, _ n: UInt) {
    Strided.map(a, ia, into: c, ic, count: n) { Float($0) }
}

/// 32-bit whole numbers as floating point.
@c
public func vDSP_vflt32D(_ a: UnsafePointer<Int32>, _ ia: Int, _ c: UnsafeMutablePointer<Double>, _ ic: Int, _ n: UInt) {
    Strided.map(a, ia, into: c, ic, count: n) { Double($0) }
}

/// 8-bit whole numbers without a sign as floating point.
@c
public func vDSP_vfltu8(_ a: UnsafePointer<UInt8>, _ ia: Int, _ c: UnsafeMutablePointer<Float>, _ ic: Int, _ n: UInt) {
    Strided.map(a, ia, into: c, ic, count: n) { Float($0) }
}

/// 8-bit whole numbers without a sign as floating point.
@c
public func vDSP_vfltu8D(_ a: UnsafePointer<UInt8>, _ ia: Int, _ c: UnsafeMutablePointer<Double>, _ ic: Int, _ n: UInt) {
    Strided.map(a, ia, into: c, ic, count: n) { Double($0) }
}

/// 16-bit whole numbers without a sign as floating point.
@c
public func vDSP_vfltu16(_ a: UnsafePointer<UInt16>, _ ia: Int, _ c: UnsafeMutablePointer<Float>, _ ic: Int, _ n: UInt) {
    Strided.map(a, ia, into: c, ic, count: n) { Float($0) }
}

/// 16-bit whole numbers without a sign as floating point.
@c
public func vDSP_vfltu16D(_ a: UnsafePointer<UInt16>, _ ia: Int, _ c: UnsafeMutablePointer<Double>, _ ic: Int, _ n: UInt) {
    Strided.map(a, ia, into: c, ic, count: n) { Double($0) }
}

/// 32-bit whole numbers without a sign as floating point.
@c
public func vDSP_vfltu32(_ a: UnsafePointer<UInt32>, _ ia: Int, _ c: UnsafeMutablePointer<Float>, _ ic: Int, _ n: UInt) {
    Strided.map(a, ia, into: c, ic, count: n) { Float($0) }
}

/// 32-bit whole numbers without a sign as floating point.
@c
public func vDSP_vfltu32D(_ a: UnsafePointer<UInt32>, _ ia: Int, _ c: UnsafeMutablePointer<Double>, _ ic: Int, _ n: UInt) {
    Strided.map(a, ia, into: c, ic, count: n) { Double($0) }
}

/// Single precision to double.
@c
public func vDSP_vspdp(_ a: UnsafePointer<Float>, _ ia: Int, _ c: UnsafeMutablePointer<Double>, _ ic: Int, _ n: UInt) {
    Strided.map(a, ia, into: c, ic, count: n) { Double($0) }
}

/// Double precision to single.
@c
public func vDSP_vdpsp(_ a: UnsafePointer<Double>, _ ia: Int, _ c: UnsafeMutablePointer<Float>, _ ic: Int, _ n: UInt) {
    Strided.map(a, ia, into: c, ic, count: n) { Float($0) }
}

// Decibels: 20 times the logarithm for amplitudes, 10 times for powers.
/// Amplitudes or powers as decibels against a reference.
@c
public func vDSP_vdbcon(_ a: UnsafePointer<Float>, _ ia: Int, _ b: UnsafePointer<Float>, _ c: UnsafeMutablePointer<Float>,
                        _ ic: Int, _ n: UInt, _ f: UInt32) {
    let reference = b.pointee, factor: Float = f != 0 ? 20 : 10
    Strided.map(a, ia, into: c, ic, count: n) { factor * Float.log10($0 / reference) }
}

/// Amplitudes or powers as decibels against a reference.
@c
public func vDSP_vdbconD(_ a: UnsafePointer<Double>, _ ia: Int, _ b: UnsafePointer<Double>,
                         _ c: UnsafeMutablePointer<Double>, _ ic: Int, _ n: UInt, _ f: UInt32) {
    let reference = b.pointee, factor: Double = f != 0 ? 20 : 10
    Strided.map(a, ia, into: c, ic, count: n) { factor * Double.log10($0 / reference) }
}
