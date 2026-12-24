import vecLibPrivate

// vDSP's filters: sections of two poles and two zeros in a row, the same over several channels, the difference
// equation, decimation, and filters over an image.

/// A setup for sections of two poles and two zeros in a row.
@c
public func vDSP_biquad_CreateSetup(_ coefficients: UnsafePointer<Double>, _ m: UInt) -> OpaquePointer? {
    owned(BiquadSetup(coefficients: coefficients, sections: Int(m)))
}

/// A setup for sections of two poles and two zeros in a row.
@c
public func vDSP_biquad_CreateSetupD(_ coefficients: UnsafePointer<Double>, _ m: UInt) -> OpaquePointer? {
    owned(BiquadSetup(coefficients: coefficients, sections: Int(m)))
}

/// Destroys a setup.
@c
public func vDSP_biquad_DestroySetup(_ setup: OpaquePointer?) {
    destroy(setup)
}

/// Destroys a setup.
@c
public func vDSP_biquad_DestroySetupD(_ setup: OpaquePointer?) {
    destroy(setup)
}

/// Filters a signal through a setup's sections, with the delays the caller keeps.
@c
public func vDSP_biquad(_ setup: OpaquePointer, _ delay: UnsafeMutablePointer<Float>, _ x: UnsafePointer<Float>, _ ix: Int,
                        _ y: UnsafeMutablePointer<Float>, _ iy: Int, _ n: UInt) {
    let setup: BiquadSetup = borrowed(setup)
    Filter.biquad(coefficients: setup.coefficients, sections: setup.sections, delay: delay, x, ix, into: y, iy, count: n)
}

/// Filters a signal through a setup's sections, with the delays the caller keeps.
@c
public func vDSP_biquadD(_ setup: OpaquePointer, _ delay: UnsafeMutablePointer<Double>, _ x: UnsafePointer<Double>,
                         _ ix: Int, _ y: UnsafeMutablePointer<Double>, _ iy: Int, _ n: UInt) {
    let setup: BiquadSetup = borrowed(setup)
    Filter.biquad(coefficients: setup.coefficients, sections: setup.sections, delay: delay, x, ix, into: y, iy, count: n)
}

/// A setup for sections in a row over several channels.
@c
public func vDSP_biquadm_CreateSetup(_ coeffs: UnsafePointer<Double>, _ m: UInt, _ n: UInt) -> OpaquePointer? {
    owned(MultichannelBiquadSetup<Float>(coefficients: coeffs, sections: Int(m), channels: Int(n)))
}

/// A setup for sections in a row over several channels.
@c
public func vDSP_biquadm_CreateSetupD(_ coeffs: UnsafePointer<Double>, _ m: UInt, _ n: UInt) -> OpaquePointer? {
    owned(MultichannelBiquadSetup<Double>(coefficients: coeffs, sections: Int(m), channels: Int(n)))
}

/// Destroys a setup.
@c
public func vDSP_biquadm_DestroySetup(_ setup: OpaquePointer) {
    destroy(setup)
}

/// Destroys a setup.
@c
public func vDSP_biquadm_DestroySetupD(_ setup: OpaquePointer) {
    destroy(setup)
}

/// Filters each channel's signal through a setup's sections.
@c
public func vDSP_biquadm(_ setup: OpaquePointer, _ x: UnsafeMutablePointer<UnsafePointer<Float>>, _ ix: Int,
                         _ y: UnsafeMutablePointer<UnsafeMutablePointer<Float>>, _ iy: Int, _ n: UInt) {
    let setup: MultichannelBiquadSetup<Float> = borrowed(setup)
    setup.run(x, ix, into: y, iy, count: n)
}

/// Filters each channel's signal through a setup's sections.
@c
public func vDSP_biquadmD(_ setup: OpaquePointer, _ x: UnsafeMutablePointer<UnsafePointer<Double>>, _ ix: Int,
                          _ y: UnsafeMutablePointer<UnsafeMutablePointer<Double>>, _ iy: Int, _ n: UInt) {
    let setup: MultichannelBiquadSetup<Double> = borrowed(setup)
    setup.run(x, ix, into: y, iy, count: n)
}

/// The difference equation of two poles and two zeros.
@c
public func vDSP_deq22(_ a: UnsafePointer<Float>, _ ia: Int, _ b: UnsafePointer<Float>, _ c: UnsafeMutablePointer<Float>,
                       _ ic: Int, _ n: UInt) {
    Filter.difference(a, ia, coefficients: b, into: c, ic, count: n)
}

/// The difference equation of two poles and two zeros.
@c
public func vDSP_deq22D(_ a: UnsafePointer<Double>, _ ia: Int, _ b: UnsafePointer<Double>,
                        _ c: UnsafeMutablePointer<Double>, _ ic: Int, _ n: UInt) {
    Filter.difference(a, ia, coefficients: b, into: c, ic, count: n)
}

/// Every so many outputs of a filter.
@c
public func vDSP_desamp(_ a: UnsafePointer<Float>, _ df: Int, _ f: UnsafePointer<Float>, _ c: UnsafeMutablePointer<Float>,
                        _ n: UInt, _ p: UInt) {
    Filter.decimate(a, factor: df, filter: f, into: c, count: n, taps: p)
}

/// Every so many outputs of a filter.
@c
public func vDSP_desampD(_ a: UnsafePointer<Double>, _ df: Int, _ f: UnsafePointer<Double>,
                         _ c: UnsafeMutablePointer<Double>, _ n: UInt, _ p: UInt) {
    Filter.decimate(a, factor: df, filter: f, into: c, count: n, taps: p)
}

/// A filter over an image.
@c
public func vDSP_imgfir(_ a: UnsafePointer<Float>, _ nr: UInt, _ nc: UInt, _ f: UnsafePointer<Float>,
                        _ c: UnsafeMutablePointer<Float>, _ p: UInt, _ q: UInt) {
    Filter.image(a, rows: nr, columns: nc, filter: f, into: c, p: p, q: q)
}

/// A filter over an image.
@c
public func vDSP_imgfirD(_ a: UnsafePointer<Double>, _ nr: UInt, _ nc: UInt, _ f: UnsafePointer<Double>,
                         _ c: UnsafeMutablePointer<Double>, _ p: UInt, _ q: UInt) {
    Filter.image(a, rows: nr, columns: nc, filter: f, into: c, p: p, q: q)
}

/// A filter of 3 by 3 over an image.
@c
public func vDSP_f3x3(_ a: UnsafePointer<Float>, _ nr: UInt, _ nc: UInt, _ f: UnsafePointer<Float>,
                      _ c: UnsafeMutablePointer<Float>) {
    Filter.image(a, rows: nr, columns: nc, filter: f, into: c, p: 3, q: 3)
}

/// A filter of 3 by 3 over an image.
@c
public func vDSP_f3x3D(_ a: UnsafePointer<Double>, _ nr: UInt, _ nc: UInt, _ f: UnsafePointer<Double>,
                       _ c: UnsafeMutablePointer<Double>) {
    Filter.image(a, rows: nr, columns: nc, filter: f, into: c, p: 3, q: 3)
}

/// A filter of 5 by 5 over an image.
@c
public func vDSP_f5x5(_ a: UnsafePointer<Float>, _ nr: UInt, _ nc: UInt, _ f: UnsafePointer<Float>,
                      _ c: UnsafeMutablePointer<Float>) {
    Filter.image(a, rows: nr, columns: nc, filter: f, into: c, p: 5, q: 5)
}

/// A filter of 5 by 5 over an image.
@c
public func vDSP_f5x5D(_ a: UnsafePointer<Double>, _ nr: UInt, _ nc: UInt, _ f: UnsafePointer<Double>,
                       _ c: UnsafeMutablePointer<Double>) {
    Filter.image(a, rows: nr, columns: nc, filter: f, into: c, p: 5, q: 5)
}
