import vecLibPrivate

// vDSP's Fourier and cosine transforms. A setup is an object the caller owns until it destroys it; the ones for
// lengths that are powers of two hold nothing the transform needs.

/// A setup for transforms of lengths that are powers of two.
@c
public func vDSP_create_fftsetup(_ log2n: UInt, _ radix: Int32) -> OpaquePointer? {
    owned(TransformSetup(length: Int(log2n), direction: radix, kind: .complex))
}

/// A setup for transforms of lengths that are powers of two.
@c
public func vDSP_create_fftsetupD(_ log2n: UInt, _ radix: Int32) -> OpaquePointer? {
    owned(TransformSetup(length: Int(log2n), direction: radix, kind: .complex))
}

/// Destroys a setup.
@c
public func vDSP_destroy_fftsetup(_ setup: OpaquePointer?) {
    destroy(setup)
}

/// Destroys a setup.
@c
public func vDSP_destroy_fftsetupD(_ setup: OpaquePointer?) {
    destroy(setup)
}

/// The Fourier transform of complex numbers, in place.
@c
public func vDSP_fft_zip(_ setup: OpaquePointer, _ c: UnsafeRawPointer, _ ic: Int, _ log2N: UInt, _ direction: Int32) {
    Fourier.complex(Split<Float>(at: c), ic, into: Split(at: c), ic, count: 1 << Int(log2N), forward: direction >= 0)
}

/// The Fourier transform of complex numbers, in place.
@c
public func vDSP_fft_zipD(_ setup: OpaquePointer, _ c: UnsafeRawPointer, _ ic: Int, _ log2N: UInt, _ direction: Int32) {
    Fourier.complex(Split<Double>(at: c), ic, into: Split(at: c), ic, count: 1 << Int(log2N), forward: direction >= 0)
}

/// The Fourier transform of complex numbers.
@c
public func vDSP_fft_zop(_ setup: OpaquePointer, _ a: UnsafeRawPointer, _ ia: Int, _ c: UnsafeRawPointer, _ ic: Int,
                         _ log2N: UInt, _ direction: Int32) {
    Fourier.complex(Split<Float>(at: a), ia, into: Split(at: c), ic, count: 1 << Int(log2N), forward: direction >= 0)
}

/// The Fourier transform of complex numbers.
@c
public func vDSP_fft_zopD(_ setup: OpaquePointer, _ a: UnsafeRawPointer, _ ia: Int, _ c: UnsafeRawPointer, _ ic: Int,
                          _ log2N: UInt, _ direction: Int32) {
    Fourier.complex(Split<Double>(at: a), ia, into: Split(at: c), ic, count: 1 << Int(log2N), forward: direction >= 0)
}

/// The Fourier transform of real numbers held as complex pairs, in place.
@c
public func vDSP_fft_zrip(_ setup: OpaquePointer, _ c: UnsafeRawPointer, _ ic: Int, _ log2N: UInt, _ direction: Int32) {
    Fourier.real(Split<Float>(at: c), ic, into: Split(at: c), ic, count: 1 << Int(log2N), forward: direction >= 0)
}

/// The Fourier transform of real numbers held as complex pairs, in place.
@c
public func vDSP_fft_zripD(_ setup: OpaquePointer, _ c: UnsafeRawPointer, _ ic: Int, _ log2N: UInt, _ direction: Int32) {
    Fourier.real(Split<Double>(at: c), ic, into: Split(at: c), ic, count: 1 << Int(log2N), forward: direction >= 0)
}

/// The Fourier transform of real numbers held as complex pairs.
@c
public func vDSP_fft_zrop(_ setup: OpaquePointer, _ a: UnsafeRawPointer, _ ia: Int, _ c: UnsafeRawPointer, _ ic: Int,
                          _ log2N: UInt, _ direction: Int32) {
    Fourier.real(Split<Float>(at: a), ia, into: Split(at: c), ic, count: 1 << Int(log2N), forward: direction >= 0)
}

/// The Fourier transform of real numbers held as complex pairs.
@c
public func vDSP_fft_zropD(_ setup: OpaquePointer, _ a: UnsafeRawPointer, _ ia: Int, _ c: UnsafeRawPointer, _ ic: Int,
                           _ log2N: UInt, _ direction: Int32) {
    Fourier.real(Split<Double>(at: a), ia, into: Split(at: c), ic, count: 1 << Int(log2N), forward: direction >= 0)
}

// Rows of 2^P7 elements, 2^P8 of them.
/// The Fourier transform of complex numbers in two dimensions.
@c
public func vDSP_fft2d_zop(_ setup: OpaquePointer, _ a: UnsafeRawPointer, _ ia0: Int, _ ia1: Int, _ c: UnsafeRawPointer,
                           _ ic0: Int, _ ic1: Int, _ log2N0: UInt, _ log2N1: UInt, _ direction: Int32) {
    Fourier.complex2D(Split<Float>(at: a), ia0, ia1, into: Split(at: c), ic0, ic1, columns: 1 << Int(log2N0),
        rows: 1 << Int(log2N1), forward: direction >= 0)
}

/// The Fourier transform of complex numbers in two dimensions.
@c
public func vDSP_fft2d_zopD(_ setup: OpaquePointer, _ a: UnsafeRawPointer, _ ia0: Int, _ ia1: Int, _ c: UnsafeRawPointer,
                            _ ic0: Int, _ ic1: Int, _ log2N0: UInt, _ log2N1: UInt, _ direction: Int32) {
    Fourier.complex2D(Split<Double>(at: a), ia0, ia1, into: Split(at: c), ic0, ic1, columns: 1 << Int(log2N0),
        rows: 1 << Int(log2N1), forward: direction >= 0)
}


// MARK: - Transforms of other lengths

/// A setup for a complex transform of a length, or nothing when the length isn't one that is done.
@c
public func vDSP_DFT_zop_CreateSetup(_ previous: OpaquePointer?, _ length: UInt, _ direction: Int32) -> OpaquePointer? {
    guard Fourier.accepts(length: length, real: false, single: Float.isSingle) else { return nil }
    return owned(TransformSetup(length: Int(length), direction: direction, kind: .complex))
}

/// A setup for a complex transform of a length, or nothing when the length isn't one that is done.
@c
public func vDSP_DFT_zop_CreateSetupD(_ previous: OpaquePointer?, _ length: UInt, _ direction: Int32) -> OpaquePointer? {
    guard Fourier.accepts(length: length, real: false, single: Double.isSingle) else { return nil }
    return owned(TransformSetup(length: Int(length), direction: direction, kind: .complex))
}

/// A setup for a real transform of a length, or nothing when the length isn't one that is done.
@c
public func vDSP_DFT_zrop_CreateSetup(_ previous: OpaquePointer?, _ length: UInt, _ direction: Int32) -> OpaquePointer? {
    guard Fourier.accepts(length: length, real: true, single: Float.isSingle) else { return nil }
    return owned(TransformSetup(length: Int(length), direction: direction, kind: .real))
}

/// A setup for a real transform of a length, or nothing when the length isn't one that is done.
@c
public func vDSP_DFT_zrop_CreateSetupD(_ previous: OpaquePointer?, _ length: UInt, _ direction: Int32) -> OpaquePointer? {
    guard Fourier.accepts(length: length, real: true, single: Double.isSingle) else { return nil }
    return owned(TransformSetup(length: Int(length), direction: direction, kind: .real))
}

/// The transform a setup was made for.
@c
public func vDSP_DFT_Execute(_ setup: OpaquePointer, _ ir: UnsafePointer<Float>, _ ii: UnsafePointer<Float>,
                             _ or3: UnsafeMutablePointer<Float>, _ oi: UnsafeMutablePointer<Float>) {
    let setup: TransformSetup = borrowed(setup)
    let from = Split<Float>(real: .init(mutating: ir), imaginary: .init(mutating: ii)), to = Split(real: or3, imaginary: oi)
    if setup.kind == .real {
        Fourier.real(from, 1, into: to, 1, count: setup.length, forward: setup.direction >= 0)
    } else {
        Fourier.complex(from, 1, into: to, 1, count: setup.length, forward: setup.direction >= 0)
    }
}

/// The transform a setup was made for.
@c
public func vDSP_DFT_ExecuteD(_ setup: OpaquePointer, _ ir: UnsafePointer<Double>, _ ii: UnsafePointer<Double>,
                              _ or3: UnsafeMutablePointer<Double>, _ oi: UnsafeMutablePointer<Double>) {
    let setup: TransformSetup = borrowed(setup)
    let from = Split<Double>(real: .init(mutating: ir), imaginary: .init(mutating: ii)), to = Split(real: or3,
        imaginary: oi)
    if setup.kind == .real {
        Fourier.real(from, 1, into: to, 1, count: setup.length, forward: setup.direction >= 0)
    } else {
        Fourier.complex(from, 1, into: to, 1, count: setup.length, forward: setup.direction >= 0)
    }
}

/// Destroys a setup.
@c
public func vDSP_DFT_DestroySetup(_ setup: OpaquePointer?) {
    destroy(setup)
}

/// Destroys a setup.
@c
public func vDSP_DFT_DestroySetupD(_ setup: OpaquePointer?) {
    destroy(setup)
}

/// A setup for a transform of numbers held as pairs.
@c
public func vDSP_DFT_Interleaved_CreateSetup(_ previous: OpaquePointer?, _ length: UInt, _ direction: Int32,
                                             _ realtoComplex: Bool) -> OpaquePointer? {
    owned(TransformSetup(length: Int(length), direction: direction, kind: realtoComplex ? .real : .complex))
}

/// A setup for a transform of numbers held as pairs.
@c
public func vDSP_DFT_Interleaved_CreateSetupD(_ previous: OpaquePointer?, _ length: UInt, _ direction: Int32,
                                              _ realtoComplex: Bool) -> OpaquePointer? {
    owned(TransformSetup(length: Int(length), direction: direction, kind: realtoComplex ? .real : .complex))
}

/// The transform a setup was made for, of numbers held as pairs.
@c
public func vDSP_DFT_Interleaved_Execute(_ setup: OpaquePointer, _ iri: UnsafePointer<Float>,
                                         _ ori: UnsafeMutablePointer<Float>) {
    let setup: TransformSetup = borrowed(setup)
    Fourier.interleaved(iri, into: ori, pairs: setup.length, real: setup.kind == .real, forward: setup.direction >= 0)
}

/// The transform a setup was made for, of numbers held as pairs.
@c
public func vDSP_DFT_Interleaved_ExecuteD(_ setup: OpaquePointer, _ iri: UnsafePointer<Double>,
                                          _ ori: UnsafeMutablePointer<Double>) {
    let setup: TransformSetup = borrowed(setup)
    Fourier.interleaved(iri, into: ori, pairs: setup.length, real: setup.kind == .real, forward: setup.direction >= 0)
}

/// Destroys a setup.
@c
public func vDSP_DFT_Interleaved_DestroySetup(_ setup: OpaquePointer?) {
    destroy(setup)
}

/// Destroys a setup.
@c
public func vDSP_DFT_Interleaved_DestroySetupD(_ setup: OpaquePointer?) {
    destroy(setup)
}

// Cosine transforms of kinds 2, 3 and 4, from a setup vDSP_DFT_DestroySetup destroys.
/// A setup for a cosine transform, or nothing when the length or the kind isn't one that is done.
@c
public func vDSP_DCT_CreateSetup(_ previous: OpaquePointer?, _ length: UInt, _ type: Int32) -> OpaquePointer? {
    guard Fourier.acceptsCosine(length: length, kind: type) else { return nil }
    return owned(TransformSetup(length: Int(length), direction: type, kind: .cosine))
}

/// The cosine transform a setup was made for.
@c
public func vDSP_DCT_Execute(_ setup: OpaquePointer, _ input: UnsafePointer<Float>, _ output: UnsafeMutablePointer<Float>) {
    let setup: TransformSetup = borrowed(setup)
    Fourier.cosine(input, into: output, count: setup.length, kind: setup.direction)
}
