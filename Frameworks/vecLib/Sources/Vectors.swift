import vecLibPrivate

// vDSP's vectors as sequences: making them, ordering them, sums that run or slide, integration, tables, matrices
// and windows.

/// A ramp from a first value by a step.
@c
public func vDSP_vramp(_ a: UnsafePointer<Float>, _ b: UnsafePointer<Float>, _ c: UnsafeMutablePointer<Float>, _ ic: Int,
                       _ n: UInt) {
    let first = a.pointee, rise = b.pointee
    Strided.fill(c, ic, count: n) { first + Float($0) * rise }
}

/// A ramp from a first value by a step.
@c
public func vDSP_vrampD(_ a: UnsafePointer<Double>, _ b: UnsafePointer<Double>, _ c: UnsafeMutablePointer<Double>,
                        _ ic: Int, _ n: UInt) {
    let first = a.pointee, rise = b.pointee
    Strided.fill(c, ic, count: n) { first + Double($0) * rise }
}

// From one value to another in even steps.
/// A ramp from one value to another.
@c
public func vDSP_vgen(_ a: UnsafePointer<Float>, _ b: UnsafePointer<Float>, _ c: UnsafeMutablePointer<Float>, _ ic: Int,
                      _ n: UInt) {
    let first = a.pointee, final = b.pointee, steps = Float(n) - 1
    Strided.fill(c, ic, count: n) { n > 1 ? first + (final - first) * Float($0) / steps : first }
}

/// A ramp from one value to another.
@c
public func vDSP_vgenD(_ a: UnsafePointer<Double>, _ b: UnsafePointer<Double>, _ c: UnsafeMutablePointer<Double>,
                       _ ic: Int, _ n: UInt) {
    let first = a.pointee, final = b.pointee, steps = Double(n) - 1
    Strided.fill(c, ic, count: n) { n > 1 ? first + (final - first) * Double($0) / steps : first }
}

/// One value in every element.
@c
public func vDSP_vfill(_ a: UnsafePointer<Float>, _ c: UnsafeMutablePointer<Float>, _ ic: Int, _ n: UInt) {
    let value = a.pointee
    Strided.fill(c, ic, count: n) { _ in value }
}

/// One value in every element.
@c
public func vDSP_vfillD(_ a: UnsafePointer<Double>, _ c: UnsafeMutablePointer<Double>, _ ic: Int, _ n: UInt) {
    let value = a.pointee
    Strided.fill(c, ic, count: n) { _ in value }
}

/// Zero in every element.
@c
public func vDSP_vclr(_ c: UnsafeMutablePointer<Float>, _ ic: Int, _ n: UInt) {
    Strided.fill(c, ic, count: n) { _ in 0 }
}

/// Zero in every element.
@c
public func vDSP_vclrD(_ c: UnsafeMutablePointer<Double>, _ ic: Int, _ n: UInt) {
    Strided.fill(c, ic, count: n) { _ in 0 }
}

/// Turns a vector about.
@c
public func vDSP_vrvrs(_ c: UnsafeMutablePointer<Float>, _ ic: Int, _ n: UInt) {
    Vector.reverse(c, ic, count: n)
}

/// Turns a vector about.
@c
public func vDSP_vrvrsD(_ c: UnsafeMutablePointer<Double>, _ ic: Int, _ n: UInt) {
    Vector.reverse(c, ic, count: n)
}

/// Exchanges two vectors.
@c
public func vDSP_vswap(_ a: UnsafeMutablePointer<Float>, _ ia: Int, _ b: UnsafeMutablePointer<Float>, _ ib: Int,
                       _ n: UInt) {
    Vector.swap(a, ia, b, ib, count: n)
}

/// Exchanges two vectors.
@c
public func vDSP_vswapD(_ a: UnsafeMutablePointer<Double>, _ ia: Int, _ b: UnsafeMutablePointer<Double>, _ ib: Int,
                        _ n: UInt) {
    Vector.swap(a, ia, b, ib, count: n)
}

/// Sorts a vector, descending when the order is negative.
@c
public func vDSP_vsort(_ c: UnsafeMutablePointer<Float>, _ n: UInt, _ order: Int32) {
    Vector.sort(c, count: n, order: order)
}

/// Sorts a vector, descending when the order is negative.
@c
public func vDSP_vsortD(_ c: UnsafeMutablePointer<Double>, _ n: UInt, _ order: Int32) {
    Vector.sort(c, count: n, order: order)
}

/// Sorts indices by the elements they name.
@c
public func vDSP_vsorti(_ c: UnsafePointer<Float>, _ i: UnsafeMutablePointer<UInt>,
                        _ temporary: UnsafeMutablePointer<UInt>?, _ n: UInt, _ order: Int32) {
    Vector.sortIndices(c, i, count: n, order: order)
}

/// Sorts indices by the elements they name.
@c
public func vDSP_vsortiD(_ c: UnsafePointer<Double>, _ i: UnsafeMutablePointer<UInt>,
                         _ temporary: UnsafeMutablePointer<UInt>?, _ n: UInt, _ order: Int32) {
    Vector.sortIndices(c, i, count: n, order: order)
}

/// The elements whose gate is not zero, one after another.
@c
public func vDSP_vcmprs(_ a: UnsafePointer<Float>, _ ia: Int, _ b: UnsafePointer<Float>, _ ib: Int,
                        _ c: UnsafeMutablePointer<Float>, _ ic: Int, _ n: UInt) {
    Vector.compress(a, ia, gate: b, ib, into: c, ic, count: n)
}

/// The elements whose gate is not zero, one after another.
@c
public func vDSP_vcmprsD(_ a: UnsafePointer<Double>, _ ia: Int, _ b: UnsafePointer<Double>, _ ib: Int,
                         _ c: UnsafeMutablePointer<Double>, _ ic: Int, _ n: UInt) {
    Vector.compress(a, ia, gate: b, ib, into: c, ic, count: n)
}

/// The elements at indices that count from 1.
@c
public func vDSP_vgathr(_ a: UnsafePointer<Float>, _ b: UnsafePointer<UInt>, _ ib: Int, _ c: UnsafeMutablePointer<Float>,
                        _ ic: Int, _ n: UInt) {
    Vector.gather(a, indices: b, ib, into: c, ic, count: n)
}

/// The elements at indices that count from 1.
@c
public func vDSP_vgathrD(_ a: UnsafePointer<Double>, _ b: UnsafePointer<UInt>, _ ib: Int,
                         _ c: UnsafeMutablePointer<Double>, _ ic: Int, _ n: UInt) {
    Vector.gather(a, indices: b, ib, into: c, ic, count: n)
}

/// The elements at indices given as floating point.
@c
public func vDSP_vindex(_ a: UnsafePointer<Float>, _ b: UnsafePointer<Float>, _ ib: Int, _ c: UnsafeMutablePointer<Float>,
                        _ ic: Int, _ n: UInt) {
    Vector.index(a, indices: b, ib, into: c, ic, count: n)
}

/// The elements at indices given as floating point.
@c
public func vDSP_vindexD(_ a: UnsafePointer<Double>, _ b: UnsafePointer<Double>, _ ib: Int,
                         _ c: UnsafeMutablePointer<Double>, _ ic: Int, _ n: UInt) {
    Vector.index(a, indices: b, ib, into: c, ic, count: n)
}

/// A vector read between its elements.
@c
public func vDSP_vlint(_ a: UnsafePointer<Float>, _ b: UnsafePointer<Float>, _ ib: Int, _ c: UnsafeMutablePointer<Float>,
                       _ ic: Int, _ n: UInt, _ m: UInt) {
    Vector.interpolate(a, positions: b, ib, into: c, ic, count: n)
}

/// A vector read between its elements.
@c
public func vDSP_vlintD(_ a: UnsafePointer<Double>, _ b: UnsafePointer<Double>, _ ib: Int,
                        _ c: UnsafeMutablePointer<Double>, _ ic: Int, _ n: UInt, _ m: UInt) {
    Vector.interpolate(a, positions: b, ib, into: c, ic, count: n)
}

/// A table read between its entries at scaled positions.
@c
public func vDSP_vtabi(_ a: UnsafePointer<Float>, _ ia: Int, _ s1: UnsafePointer<Float>, _ s2: UnsafePointer<Float>,
                       _ c: UnsafePointer<Float>, _ m: UInt, _ d: UnsafeMutablePointer<Float>, _ id: Int, _ n: UInt) {
    Vector.lookup(a, ia, scale: s1.pointee, offset: s2.pointee, table: c, entries: m, into: d, id, count: n)
}

/// A table read between its entries at scaled positions.
@c
public func vDSP_vtabiD(_ a: UnsafePointer<Double>, _ ia: Int, _ s1: UnsafePointer<Double>, _ s2: UnsafePointer<Double>,
                        _ c: UnsafePointer<Double>, _ m: UInt, _ d: UnsafeMutablePointer<Double>, _ id: Int, _ n: UInt) {
    Vector.lookup(a, ia, scale: s1.pointee, offset: s2.pointee, table: c, entries: m, into: d, id, count: n)
}

/// A polynomial of each element.
@c
public func vDSP_vpoly(_ a: UnsafePointer<Float>, _ ia: Int, _ b: UnsafePointer<Float>, _ ib: Int,
                       _ c: UnsafeMutablePointer<Float>, _ ic: Int, _ n: UInt, _ p: UInt) {
    Vector.polynomial(a, ia, of: b, ib, into: c, ic, count: n, degree: p)
}

/// A polynomial of each element.
@c
public func vDSP_vpolyD(_ a: UnsafePointer<Double>, _ ia: Int, _ b: UnsafePointer<Double>, _ ib: Int,
                        _ c: UnsafeMutablePointer<Double>, _ ic: Int, _ n: UInt, _ p: UInt) {
    Vector.polynomial(a, ia, of: b, ib, into: c, ic, count: n, degree: p)
}

/// From one vector into another, evenly.
@c
public func vDSP_vtmerg(_ a: UnsafePointer<Float>, _ ia: Int, _ b: UnsafePointer<Float>, _ ib: Int,
                        _ c: UnsafeMutablePointer<Float>, _ ic: Int, _ n: UInt) {
    Vector.merge(a, ia, b, ib, into: c, ic, count: n)
}

/// From one vector into another, evenly.
@c
public func vDSP_vtmergD(_ a: UnsafePointer<Double>, _ ia: Int, _ b: UnsafePointer<Double>, _ ib: Int,
                         _ c: UnsafeMutablePointer<Double>, _ ic: Int, _ n: UInt) {
    Vector.merge(a, ia, b, ib, into: c, ic, count: n)
}

/// The sum of each run of so many elements.
@c
public func vDSP_vswsum(_ a: UnsafePointer<Float>, _ ia: Int, _ c: UnsafeMutablePointer<Float>, _ ic: Int, _ n: UInt,
                        _ p: UInt) {
    Vector.slidingSum(a, ia, into: c, ic, count: n, window: p)
}

/// The sum of each run of so many elements.
@c
public func vDSP_vswsumD(_ a: UnsafePointer<Double>, _ ia: Int, _ c: UnsafeMutablePointer<Double>, _ ic: Int, _ n: UInt,
                         _ p: UInt) {
    Vector.slidingSum(a, ia, into: c, ic, count: n, window: p)
}

/// The greatest of each run of so many elements.
@c
public func vDSP_vswmax(_ a: UnsafePointer<Float>, _ ia: Int, _ c: UnsafeMutablePointer<Float>, _ ic: Int, _ n: UInt,
                        _ windowLength: UInt) {
    Vector.slidingMaximum(a, ia, into: c, ic, count: n, window: windowLength)
}

/// The greatest of each run of so many elements.
@c
public func vDSP_vswmaxD(_ a: UnsafePointer<Double>, _ ia: Int, _ c: UnsafeMutablePointer<Double>, _ ic: Int, _ n: UInt,
                         _ windowLength: UInt) {
    Vector.slidingMaximum(a, ia, into: c, ic, count: n, window: windowLength)
}

/// The sum so far, scaled.
@c
public func vDSP_vrsum(_ a: UnsafePointer<Float>, _ ia: Int, _ s: UnsafePointer<Float>, _ c: UnsafeMutablePointer<Float>,
                       _ ic: Int, _ n: UInt) {
    Vector.runningSum(a, ia, scale: s.pointee, into: c, ic, count: n)
}

/// The sum so far, scaled.
@c
public func vDSP_vrsumD(_ a: UnsafePointer<Double>, _ ia: Int, _ s: UnsafePointer<Double>,
                        _ c: UnsafeMutablePointer<Double>, _ ic: Int, _ n: UInt) {
    Vector.runningSum(a, ia, scale: s.pointee, into: c, ic, count: n)
}

/// The integral so far, by trapezoids.
@c
public func vDSP_vtrapz(_ a: UnsafePointer<Float>, _ ia: Int, _ b: UnsafePointer<Float>, _ c: UnsafeMutablePointer<Float>,
                        _ ic: Int, _ n: UInt) {
    Vector.trapezoids(a, ia, step: b.pointee, into: c, ic, count: n)
}

/// The integral so far, by trapezoids.
@c
public func vDSP_vtrapzD(_ a: UnsafePointer<Double>, _ ia: Int, _ b: UnsafePointer<Double>,
                         _ c: UnsafeMutablePointer<Double>, _ ic: Int, _ n: UInt) {
    Vector.trapezoids(a, ia, step: b.pointee, into: c, ic, count: n)
}

/// The integral so far, by Simpson's rule.
@c
public func vDSP_vsimps(_ a: UnsafePointer<Float>, _ ia: Int, _ b: UnsafePointer<Float>, _ c: UnsafeMutablePointer<Float>,
                        _ ic: Int, _ n: UInt) {
    Vector.simpson(a, ia, step: b.pointee, into: c, ic, count: n)
}

/// The integral so far, by Simpson's rule.
@c
public func vDSP_vsimpsD(_ a: UnsafePointer<Double>, _ ia: Int, _ b: UnsafePointer<Double>,
                         _ c: UnsafeMutablePointer<Double>, _ ic: Int, _ n: UInt) {
    Vector.simpson(a, ia, step: b.pointee, into: c, ic, count: n)
}

// The ramp goes on from one call to the next: where it stopped is written back.
/// A vector times a ramp that goes on from call to call.
@c
public func vDSP_vrampmul(_ i: UnsafePointer<Float>, _ is1: Int, _ start: UnsafeMutablePointer<Float>,
                          _ step: UnsafePointer<Float>, _ o: UnsafeMutablePointer<Float>, _ os: Int, _ n: UInt) {
    start.pointee = Vector.rampMultiply(i, is1, start: start.pointee, step: step.pointee, into: o, os, count: n)
}

/// A vector times a ramp that goes on from call to call.
@c
public func vDSP_vrampmulD(_ i: UnsafePointer<Double>, _ is1: Int, _ start: UnsafeMutablePointer<Double>,
                           _ step: UnsafePointer<Double>, _ o: UnsafeMutablePointer<Double>, _ os: Int, _ n: UInt) {
    start.pointee = Vector.rampMultiply(i, is1, start: start.pointee, step: step.pointee, into: o, os, count: n)
}

/// Two vectors times one ramp that goes on from call to call.
@c
public func vDSP_vrampmul2(_ i0: UnsafePointer<Float>, _ i1: UnsafePointer<Float>, _ is2: Int,
                           _ start: UnsafeMutablePointer<Float>, _ step: UnsafePointer<Float>,
                           _ o0: UnsafeMutablePointer<Float>, _ o1: UnsafeMutablePointer<Float>, _ os: Int, _ n: UInt) {
    let first = start.pointee, rise = step.pointee
    _ = Vector.rampMultiply(i0, is2, start: first, step: rise, into: o0, os, count: n)
    start.pointee = Vector.rampMultiply(i1, is2, start: first, step: rise, into: o1, os, count: n)
}

/// Two vectors times one ramp that goes on from call to call.
@c
public func vDSP_vrampmul2D(_ i0: UnsafePointer<Double>, _ i1: UnsafePointer<Double>, _ is2: Int,
                            _ start: UnsafeMutablePointer<Double>, _ step: UnsafePointer<Double>,
                            _ o0: UnsafeMutablePointer<Double>, _ o1: UnsafeMutablePointer<Double>, _ os: Int, _ n: UInt) {
    let first = start.pointee, rise = step.pointee
    _ = Vector.rampMultiply(i0, is2, start: first, step: rise, into: o0, os, count: n)
    start.pointee = Vector.rampMultiply(i1, is2, start: first, step: rise, into: o1, os, count: n)
}

/// Adds a vector times a ramp that goes on from call to call.
@c
public func vDSP_vrampmuladd(_ i: UnsafePointer<Float>, _ is1: Int, _ start: UnsafeMutablePointer<Float>,
                             _ step: UnsafePointer<Float>, _ o: UnsafeMutablePointer<Float>, _ os: Int, _ n: UInt) {
    start.pointee = Vector.rampMultiplyAdd(i, is1, start: start.pointee, step: step.pointee, into: o, os, count: n)
}

/// Adds a vector times a ramp that goes on from call to call.
@c
public func vDSP_vrampmuladdD(_ i: UnsafePointer<Double>, _ is1: Int, _ start: UnsafeMutablePointer<Double>,
                              _ step: UnsafePointer<Double>, _ o: UnsafeMutablePointer<Double>, _ os: Int, _ n: UInt) {
    start.pointee = Vector.rampMultiplyAdd(i, is1, start: start.pointee, step: step.pointee, into: o, os, count: n)
}

/// Pairs of x and y as distance and angle.
@c
public func vDSP_polar(_ a: UnsafePointer<Float>, _ ia: Int, _ c: UnsafeMutablePointer<Float>, _ ic: Int, _ n: UInt) {
    Vector.polar(a, ia, into: c, ic, count: n)
}

/// Pairs of x and y as distance and angle.
@c
public func vDSP_polarD(_ a: UnsafePointer<Double>, _ ia: Int, _ c: UnsafeMutablePointer<Double>, _ ic: Int, _ n: UInt) {
    Vector.polar(a, ia, into: c, ic, count: n)
}

/// Pairs of distance and angle as x and y.
@c
public func vDSP_rect(_ a: UnsafePointer<Float>, _ ia: Int, _ c: UnsafeMutablePointer<Float>, _ ic: Int, _ n: UInt) {
    Vector.rectangular(a, ia, into: c, ic, count: n)
}

/// Pairs of distance and angle as x and y.
@c
public func vDSP_rectD(_ a: UnsafePointer<Double>, _ ia: Int, _ c: UnsafeMutablePointer<Double>, _ ic: Int, _ n: UInt) {
    Vector.rectangular(a, ia, into: c, ic, count: n)
}


// MARK: - Matrices

/// Copies a block of a matrix.
@c
public func vDSP_mmov(_ a: UnsafePointer<Float>, _ c: UnsafeMutablePointer<Float>, _ m: UInt, _ n: UInt, _ ta: UInt,
                      _ tc: UInt) {
    Vector.moveBlock(a, into: c, columns: m, rows: n, ta: ta, tc: tc)
}

/// Copies a block of a matrix.
@c
public func vDSP_mmovD(_ a: UnsafePointer<Double>, _ c: UnsafeMutablePointer<Double>, _ m: UInt, _ n: UInt, _ ta: UInt,
                       _ tc: UInt) {
    Vector.moveBlock(a, into: c, columns: m, rows: n, ta: ta, tc: tc)
}

/// The product of two matrices.
@c
public func vDSP_mmul(_ a: UnsafePointer<Float>, _ ia: Int, _ b: UnsafePointer<Float>, _ ib: Int,
                      _ c: UnsafeMutablePointer<Float>, _ ic: Int, _ m: UInt, _ n: UInt, _ p: UInt) {
    Vector.multiply(a, ia, b, ib, into: c, ic, m: m, n: n, p: p)
}

/// The product of two matrices.
@c
public func vDSP_mmulD(_ a: UnsafePointer<Double>, _ ia: Int, _ b: UnsafePointer<Double>, _ ib: Int,
                       _ c: UnsafeMutablePointer<Double>, _ ic: Int, _ m: UInt, _ n: UInt, _ p: UInt) {
    Vector.multiply(a, ia, b, ib, into: c, ic, m: m, n: n, p: p)
}

/// A matrix turned about its diagonal.
@c
public func vDSP_mtrans(_ a: UnsafePointer<Float>, _ ia: Int, _ c: UnsafeMutablePointer<Float>, _ ic: Int, _ m: UInt,
                        _ n: UInt) {
    Vector.transpose(a, ia, into: c, ic, m: m, n: n)
}

/// A matrix turned about its diagonal.
@c
public func vDSP_mtransD(_ a: UnsafePointer<Double>, _ ia: Int, _ c: UnsafeMutablePointer<Double>, _ ic: Int, _ m: UInt,
                         _ n: UInt) {
    Vector.transpose(a, ia, into: c, ic, m: m, n: n)
}

/// Correlation with a filter, or convolution when its stride is negative.
@c
public func vDSP_conv(_ a: UnsafePointer<Float>, _ ia: Int, _ f: UnsafePointer<Float>, _ if3: Int,
                      _ c: UnsafeMutablePointer<Float>, _ ic: Int, _ n: UInt, _ p: UInt) {
    Vector.correlate(a, ia, filter: f, if3, into: c, ic, count: n, taps: p)
}

/// Correlation with a filter, or convolution when its stride is negative.
@c
public func vDSP_convD(_ a: UnsafePointer<Double>, _ ia: Int, _ f: UnsafePointer<Double>, _ if3: Int,
                       _ c: UnsafeMutablePointer<Double>, _ ic: Int, _ n: UInt, _ p: UInt) {
    Vector.correlate(a, ia, filter: f, if3, into: c, ic, count: n, taps: p)
}


// MARK: - Windows

// The flag's first bit asks for the first half only, and its second for a Hann window whose squares average one.

/// A Hann window.
@c
public func vDSP_hann_window(_ c: UnsafeMutablePointer<Float>, _ n: UInt, _ flag: Int32) {
    let scale = flag & 2 != 0 ? 0.8164965809277260 : 0.5
    Vector.window(c, count: n, half: flag & 1 != 0) { scale * (1 - Double.cos($0)) }
}

/// A Hann window.
@c
public func vDSP_hann_windowD(_ c: UnsafeMutablePointer<Double>, _ n: UInt, _ flag: Int32) {
    let scale = flag & 2 != 0 ? 0.8164965809277260 : 0.5
    Vector.window(c, count: n, half: flag & 1 != 0) { scale * (1 - Double.cos($0)) }
}

/// A Hamming window.
@c
public func vDSP_hamm_window(_ c: UnsafeMutablePointer<Float>, _ n: UInt, _ flag: Int32) {
    Vector.window(c, count: n, half: flag & 1 != 0) { 0.54 - 0.46 * Double.cos($0) }
}

/// A Hamming window.
@c
public func vDSP_hamm_windowD(_ c: UnsafeMutablePointer<Double>, _ n: UInt, _ flag: Int32) {
    Vector.window(c, count: n, half: flag & 1 != 0) { 0.54 - 0.46 * Double.cos($0) }
}

/// A Blackman window.
@c
public func vDSP_blkman_window(_ c: UnsafeMutablePointer<Float>, _ n: UInt, _ flag: Int32) {
    Vector.window(c, count: n, half: flag & 1 != 0) { 0.42 - 0.5 * Double.cos($0) + 0.08 * Double.cos(2 * $0) }
}

/// A Blackman window.
@c
public func vDSP_blkman_windowD(_ c: UnsafeMutablePointer<Double>, _ n: UInt, _ flag: Int32) {
    Vector.window(c, count: n, half: flag & 1 != 0) { 0.42 - 0.5 * Double.cos($0) + 0.08 * Double.cos(2 * $0) }
}
