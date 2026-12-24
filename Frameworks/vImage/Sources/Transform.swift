import vImagePrivate

/// Passes bytes through a table of four floats an entry, for the C function that takes the table as an array of
/// arrays, which Swift can't declare.
@c(vimage_lookup_three_floats)
func lookupThreeFloats(_ src: UnsafePointer<vImage_Buffer>?, _ dest: UnsafePointer<vImage_Buffer>?, _ table: UnsafePointer<Float>?) -> vImage_Error {
    Transform.lookup(plane(src), plane(dest), table: UnsafeRawPointer(table), .bytesToThreeFloats)
}

@c @implementation
public func vImageMatrixMultiply_ARGB8888(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                          _ matrix: UnsafePointer<Int16>, _ divisor: Int32,
                                          _ pre_bias: UnsafePointer<Int16>!, _ post_bias: UnsafePointer<Int32>!,
                                          _ flags: vImage_Flags) -> vImage_Error {
    Transform.multiply8(plane(src), plane(dest), matrix: optional(matrix), outputs: 4, divisor: divisor, preBias: pre_bias, postBias: post_bias)
}

@c @implementation
public func vImageMatrixMultiply_ARGB8888ToPlanar8(_ src: UnsafePointer<vImage_Buffer>,
                                                   _ dest: UnsafePointer<vImage_Buffer>, _ matrix: UnsafePointer<Int16>,
                                                   _ divisor: Int32, _ pre_bias: UnsafePointer<Int16>!, _ post_bias: Int32,
                                                   _ flags: vImage_Flags) -> vImage_Error {
    withUnsafePointer(to: post_bias) { bias in
        Transform.multiply8(plane(src), plane(dest), matrix: optional(matrix), outputs: 1, divisor: divisor, preBias: pre_bias, postBias: bias)
    }
}

@c @implementation
public func vImageMatrixMultiply_ARGBFFFF(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                          _ matrix: UnsafePointer<Float>, _ pre_bias: UnsafePointer<Float>!,
                                          _ post_bias: UnsafePointer<Float>!, _ flags: vImage_Flags) -> vImage_Error {
    Transform.multiplyF(plane(src), plane(dest), matrix: optional(matrix), outputs: 4, preBias: pre_bias, postBias: post_bias)
}

@c @implementation
public func vImageMatrixMultiply_ARGBFFFFToPlanarF(_ src: UnsafePointer<vImage_Buffer>,
                                                   _ dest: UnsafePointer<vImage_Buffer>, _ matrix: UnsafePointer<Float>,
                                                   _ pre_bias: UnsafePointer<Float>!, _ post_bias: Float,
                                                   _ flags: vImage_Flags) -> vImage_Error {
    withUnsafePointer(to: post_bias) { bias in
        Transform.multiplyF(plane(src), plane(dest), matrix: optional(matrix), outputs: 1, preBias: pre_bias, postBias: bias)
    }
}

@c @implementation
public func vImageMatrixMultiply_Planar8(_ srcs: UnsafeMutablePointer<UnsafePointer<vImage_Buffer>?>,
                                         _ dests: UnsafeMutablePointer<UnsafePointer<vImage_Buffer>?>,
                                         _ src_planes: UInt32, _ dest_planes: UInt32, _ matrix: UnsafePointer<Int16>,
                                         _ divisor: Int32, _ pre_bias: UnsafePointer<Int16>!,
                                         _ post_bias: UnsafePointer<Int32>!, _ flags: vImage_Flags) -> vImage_Error {
    Transform.multiply8(planes: planes(srcs, src_planes), into: planes(dests, dest_planes), matrix: optional(matrix), divisor: divisor, preBias: pre_bias, postBias: post_bias)
}

@c @implementation
public func vImageMatrixMultiply_PlanarF(_ srcs: UnsafeMutablePointer<UnsafePointer<vImage_Buffer>?>,
                                         _ dests: UnsafeMutablePointer<UnsafePointer<vImage_Buffer>?>,
                                         _ src_planes: UInt32, _ dest_planes: UInt32, _ matrix: UnsafePointer<Float>,
                                         _ pre_bias: UnsafePointer<Float>!, _ post_bias: UnsafePointer<Float>!,
                                         _ flags: vImage_Flags) -> vImage_Error {
    Transform.multiplyF(planes: planes(srcs, src_planes), into: planes(dests, dest_planes), matrix: optional(matrix), preBias: pre_bias, postBias: post_bias)
}

@c @implementation
public func vImageCreateGammaFunction(_ gamma: Float, _ gamma_type: Int32, _ flags: vImage_Flags) -> GammaFunction! {
    Transform.Gamma(power: gamma, kind: gamma_type).map { Unmanaged.passRetained($0).toOpaque() }
}

@c @implementation
public func vImageDestroyGammaFunction(_ f: GammaFunction!) {
    if let f { Unmanaged<Transform.Gamma>.fromOpaque(f).release() }
}

@c @implementation
public func vImageGamma_PlanarF(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                _ gamma: GammaFunction!, _ flags: vImage_Flags) -> vImage_Error {
    Transform.gamma(plane(src), plane(dest), curve(gamma), .floats)
}

@c @implementation
public func vImageGamma_Planar8toPlanarF(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                         _ gamma: GammaFunction!, _ flags: vImage_Flags) -> vImage_Error {
    Transform.gamma(plane(src), plane(dest), curve(gamma), .bytesToFloats)
}

@c @implementation
public func vImageGamma_PlanarFtoPlanar8(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                         _ gamma: GammaFunction!, _ flags: vImage_Flags) -> vImage_Error {
    Transform.gamma(plane(src), plane(dest), curve(gamma), .floatsToBytes)
}

@c @implementation
public func vImagePiecewiseGamma_Planar8(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                         _ exponentialCoeffs: UnsafePointer<Float>, _ gamma: Float,
                                         _ linearCoeffs: UnsafePointer<Float>, _ boundary: Pixel_8,
                                         _ flags: vImage_Flags) -> vImage_Error {
    Transform.piecewiseGamma8(plane(src), plane(dest), exponential: optional(exponentialCoeffs), gamma: gamma, linear: optional(linearCoeffs), boundary: boundary, flags: flags)
}

@c @implementation
public func vImagePiecewiseGamma_PlanarF(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                         _ exponentialCoeffs: UnsafePointer<Float>, _ gamma: Float,
                                         _ linearCoeffs: UnsafePointer<Float>, _ boundary: Float,
                                         _ flags: vImage_Flags) -> vImage_Error {
    Transform.piecewiseGammaF(plane(src), plane(dest), exponential: optional(exponentialCoeffs), gamma: gamma, linear: optional(linearCoeffs), boundary: boundary, flags: flags)
}

@c @implementation
public func vImagePiecewisePolynomial_PlanarF(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                              _ coefficients: UnsafeMutablePointer<UnsafePointer<Float>?>,
                                              _ boundaries: UnsafePointer<Float>, _ order: UInt32, _ log2segments: UInt32,
                                              _ flags: vImage_Flags) -> vImage_Error {
    Transform.piecewisePolynomial(plane(src), plane(dest), coefficients: optional(UnsafePointer(coefficients)), boundaries: optional(boundaries),
                                  order: Int(order), log2segments: log2segments, .floats)
}

@c @implementation
public func vImagePiecewisePolynomial_Planar8toPlanarF(_ src: UnsafePointer<vImage_Buffer>,
                                                       _ dest: UnsafePointer<vImage_Buffer>,
                                                       _ coefficients: UnsafeMutablePointer<UnsafePointer<Float>?>,
                                                       _ boundaries: UnsafePointer<Float>, _ order: UInt32,
                                                       _ log2segments: UInt32, _ flags: vImage_Flags) -> vImage_Error {
    Transform.piecewisePolynomial(plane(src), plane(dest), coefficients: optional(UnsafePointer(coefficients)), boundaries: optional(boundaries),
                                  order: Int(order), log2segments: log2segments, .bytesToFloats)
}

@c @implementation
public func vImagePiecewisePolynomial_PlanarFtoPlanar8(_ src: UnsafePointer<vImage_Buffer>,
                                                       _ dest: UnsafePointer<vImage_Buffer>,
                                                       _ coefficients: UnsafeMutablePointer<UnsafePointer<Float>?>,
                                                       _ boundaries: UnsafePointer<Float>, _ order: UInt32,
                                                       _ log2segments: UInt32, _ flags: vImage_Flags) -> vImage_Error {
    Transform.piecewisePolynomial(plane(src), plane(dest), coefficients: optional(UnsafePointer(coefficients)), boundaries: optional(boundaries),
                                  order: Int(order), log2segments: log2segments, .floatsToBytes)
}

@c @implementation
public func vImageLookupTable_Planar16(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                       _ table: UnsafePointer<Pixel_16U>, _ flags: vImage_Flags) -> vImage_Error {
    Transform.lookup(plane(src), plane(dest), table: UnsafeRawPointer(optional(table)), .words)
}

@c @implementation
public func vImageLookupTable_Planar8toPlanar24(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                                _ table: UnsafePointer<UInt32>, _ flags: vImage_Flags) -> vImage_Error {
    Transform.lookup(plane(src), plane(dest), table: UnsafeRawPointer(optional(table)), .bytesToThree)
}

@c @implementation
public func vImageLookupTable_PlanarFtoPlanar8(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                               _ table: UnsafePointer<Pixel_8>, _ flags: vImage_Flags) -> vImage_Error {
    Transform.lookup(plane(src), plane(dest), table: UnsafeRawPointer(optional(table)), .floatsToBytes)
}

@c @implementation
public func vImageMultidimensionalTable_Create(_ tableData: UnsafePointer<UInt16>, _ numSrcChannels: UInt32,
                                               _ numDestChannels: UInt32,
                                               _ table_entries_per_dimension: UnsafePointer<UInt8>,
                                               _ hint: vImageMDTableUsageHint, _ flags: vImage_Flags,
                                               _ err: UnsafeMutablePointer<vImage_Error>!) -> vImage_MultidimensionalTable! {
    let (grid, failure) = Transform.Grid.make(data: optional(tableData), inputs: Int(numSrcChannels), outputs: Int(numDestChannels), entries: optional(table_entries_per_dimension), hint: hint.rawValue)
    err?.pointee = failure
    return grid.map { OpaquePointer(Unmanaged.passRetained($0).toOpaque()) }
}

@c @implementation
public func vImageMultidimensionalTable_Release(_ table: vImage_MultidimensionalTable!) -> vImage_Error {
    guard let table else { return Failure.nullPointerArgument }
    Unmanaged<Transform.Grid>.fromOpaque(UnsafeRawPointer(table)).release()
    return Failure.none
}

@c @implementation
public func vImageMultiDimensionalInterpolatedLookupTable_PlanarF(_ srcs: UnsafePointer<vImage_Buffer>,
                                                                  _ dests: UnsafePointer<vImage_Buffer>,
                                                                  _ tempBuffer: UnsafeMutableRawPointer!,
                                                                  _ table: vImage_MultidimensionalTable,
                                                                  _ method: vImage_InterpolationMethod,
                                                                  _ flags: vImage_Flags) -> vImage_Error {
    let sources = optional(srcs), destinations = optional(dests)
    let grid = unsafeBitCast(table, to: OpaquePointer?.self).map { Unmanaged<Transform.Grid>.fromOpaque(UnsafeRawPointer($0)).takeUnretainedValue() }
    return Transform.lookup({ plane(sources.unsafelyUnwrapped + $0) }, { plane(destinations.unsafelyUnwrapped + $0) },
                            hasPlanes: sources != nil && destinations != nil, grid: grid, method: method.rawValue, flags: flags)
}

@c @implementation
public func vImageFloodFill_Planar8(_ srcDest: UnsafePointer<vImage_Buffer>, _ tempBuffer: UnsafeMutableRawPointer!,
                                    _ seedX: vImagePixelCount, _ seedY: vImagePixelCount, _ newValue: Pixel_8,
                                    _ connectivity: Int32, _ flags: vImage_Flags) -> vImage_Error {
    withUnsafeBytes(of: newValue) { value in
        Transform.floodFill(plane(srcDest), seedX: seedX, seedY: seedY, value: value.baseAddress, bytes: 1, connectivity: connectivity, flags: flags)
    }
}

@c @implementation
public func vImageFloodFill_Planar16U(_ srcDest: UnsafePointer<vImage_Buffer>, _ tempBuffer: UnsafeMutableRawPointer!,
                                      _ seedX: vImagePixelCount, _ seedY: vImagePixelCount, _ newValue: Pixel_16U,
                                      _ connectivity: Int32, _ flags: vImage_Flags) -> vImage_Error {
    withUnsafeBytes(of: newValue) { value in
        Transform.floodFill(plane(srcDest), seedX: seedX, seedY: seedY, value: value.baseAddress, bytes: 2, connectivity: connectivity, flags: flags)
    }
}

@c @implementation
public func vImageFloodFill_ARGB8888(_ srcDest: UnsafePointer<vImage_Buffer>, _ tempBuffer: UnsafeMutableRawPointer!,
                                     _ seedX: vImagePixelCount, _ seedY: vImagePixelCount,
                                     _ newValue: UnsafeMutablePointer<UInt8>!, _ connectivity: Int32,
                                     _ flags: vImage_Flags) -> vImage_Error {
    Transform.floodFill(plane(srcDest), seedX: seedX, seedY: seedY, value: UnsafeRawPointer(newValue), bytes: 4, connectivity: connectivity, flags: flags)
}

@c @implementation
public func vImageFloodFill_ARGB16U(_ srcDest: UnsafePointer<vImage_Buffer>, _ tempBuffer: UnsafeMutableRawPointer!,
                                    _ seedX: vImagePixelCount, _ seedY: vImagePixelCount,
                                    _ newValue: UnsafeMutablePointer<UInt16>!, _ connectivity: Int32,
                                    _ flags: vImage_Flags) -> vImage_Error {
    Transform.floodFill(plane(srcDest), seedX: seedX, seedY: seedY, value: UnsafeRawPointer(newValue), bytes: 8, connectivity: connectivity, flags: flags)
}
