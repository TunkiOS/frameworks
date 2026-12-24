import vImagePrivate

/// The projective map between two sets of four points, for the C function that takes them as arrays of pairs,
/// which Swift can't declare.
@c(vimage_perspective_map)
func perspectiveMap(_ source: UnsafePointer<Float>?, _ destination: UnsafePointer<Float>?, _ transform: UnsafeMutablePointer<Float>?) -> vImage_Error {
    guard let source, let destination, let transform else { return Failure.nullPointerArgument }
    guard let map = Geometry.perspective(from: source, to: destination) else { return Failure.invalidParameter }
    transform.update(from: map, count: 9)
    return Failure.none
}

@c @implementation
public func vImageHorizontalReflect_Planar8(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                            _ flags: vImage_Flags) -> vImage_Error {
    Geometry.reflect(plane(src), plane(dest), Geometry.Format(.byte, 1), horizontal: true)
}

@c @implementation
public func vImageVerticalReflect_Planar8(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                          _ flags: vImage_Flags) -> vImage_Error {
    Geometry.reflect(plane(src), plane(dest), Geometry.Format(.byte, 1), horizontal: false)
}

@c @implementation
public func vImageHorizontalReflect_PlanarF(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                            _ flags: vImage_Flags) -> vImage_Error {
    Geometry.reflect(plane(src), plane(dest), Geometry.Format(.float, 1), horizontal: true)
}

@c @implementation
public func vImageVerticalReflect_PlanarF(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                          _ flags: vImage_Flags) -> vImage_Error {
    Geometry.reflect(plane(src), plane(dest), Geometry.Format(.float, 1), horizontal: false)
}

@c @implementation
public func vImageHorizontalReflect_Planar16F(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                              _ flags: vImage_Flags) -> vImage_Error {
    Geometry.reflect(plane(src), plane(dest), Geometry.Format(.half, 1), horizontal: true)
}

@c @implementation
public func vImageVerticalReflect_Planar16F(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                            _ flags: vImage_Flags) -> vImage_Error {
    Geometry.reflect(plane(src), plane(dest), Geometry.Format(.half, 1), horizontal: false)
}

@c @implementation
public func vImageHorizontalReflect_CbCr16F(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                            _ flags: vImage_Flags) -> vImage_Error {
    Geometry.reflect(plane(src), plane(dest), Geometry.Format(.half, 2), horizontal: true)
}

@c @implementation
public func vImageVerticalReflect_CbCr16F(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                          _ flags: vImage_Flags) -> vImage_Error {
    Geometry.reflect(plane(src), plane(dest), Geometry.Format(.half, 2), horizontal: false)
}

@c @implementation
public func vImageHorizontalReflect_ARGB16U(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                            _ flags: vImage_Flags) -> vImage_Error {
    Geometry.reflect(plane(src), plane(dest), Geometry.Format(.word, 4), horizontal: true)
}

@c @implementation
public func vImageVerticalReflect_ARGB16U(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                          _ flags: vImage_Flags) -> vImage_Error {
    Geometry.reflect(plane(src), plane(dest), Geometry.Format(.word, 4), horizontal: false)
}

@c @implementation
public func vImageHorizontalReflect_ARGB16F(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                            _ flags: vImage_Flags) -> vImage_Error {
    Geometry.reflect(plane(src), plane(dest), Geometry.Format(.half, 4), horizontal: true)
}

@c @implementation
public func vImageVerticalReflect_ARGB16F(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                          _ flags: vImage_Flags) -> vImage_Error {
    Geometry.reflect(plane(src), plane(dest), Geometry.Format(.half, 4), horizontal: false)
}

@c @implementation
public func vImageHorizontalReflect_ARGBFFFF(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                             _ flags: vImage_Flags) -> vImage_Error {
    Geometry.reflect(plane(src), plane(dest), Geometry.Format(.float, 4), horizontal: true)
}

@c @implementation
public func vImageVerticalReflect_ARGBFFFF(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                           _ flags: vImage_Flags) -> vImage_Error {
    Geometry.reflect(plane(src), plane(dest), Geometry.Format(.float, 4), horizontal: false)
}

@c @implementation
public func vImageRotate90_Planar8(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                   _ rotationConstant: UInt8, _ backColor: Pixel_8, _ flags: vImage_Flags) -> vImage_Error {
    withUnsafeBytes(of: backColor) { color in
        Geometry.rotate90(plane(src), plane(dest), rotation: rotationConstant, Geometry.Format(.byte, 1), color: color.baseAddress)
    }
}

@c @implementation
public func vImageRotate90_PlanarF(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                   _ rotationConstant: UInt8, _ backColor: Pixel_F, _ flags: vImage_Flags) -> vImage_Error {
    withUnsafeBytes(of: backColor) { color in
        Geometry.rotate90(plane(src), plane(dest), rotation: rotationConstant, Geometry.Format(.float, 1), color: color.baseAddress)
    }
}

@c @implementation
public func vImageRotate90_Planar16F(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                     _ rotationConstant: UInt8, _ backColor: Pixel_16F,
                                     _ flags: vImage_Flags) -> vImage_Error {
    withUnsafeBytes(of: backColor) { color in
        Geometry.rotate90(plane(src), plane(dest), rotation: rotationConstant, Geometry.Format(.half, 1), color: color.baseAddress)
    }
}

@c @implementation
public func vImageRotate90_CbCr16F(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                   _ rotationConstant: UInt8, _ backColor: UnsafePointer<UInt16>!,
                                   _ flags: vImage_Flags) -> vImage_Error {
    Geometry.rotate90(plane(src), plane(dest), rotation: rotationConstant, Geometry.Format(.half, 2), color: UnsafeRawPointer(backColor))
}

@c @implementation
public func vImageRotate90_ARGB16U(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                   _ rotationConstant: UInt8, _ backColor: UnsafePointer<UInt16>,
                                   _ flags: vImage_Flags) -> vImage_Error {
    Geometry.rotate90(plane(src), plane(dest), rotation: rotationConstant, Geometry.Format(.word, 4), color: UnsafeRawPointer(backColor))
}

@c @implementation
public func vImageRotate90_ARGB16F(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                   _ rotationConstant: UInt8, _ backColor: UnsafePointer<UInt16>!,
                                   _ flags: vImage_Flags) -> vImage_Error {
    Geometry.rotate90(plane(src), plane(dest), rotation: rotationConstant, Geometry.Format(.half, 4), color: UnsafeRawPointer(backColor))
}

@c @implementation
public func vImageRotate90_ARGBFFFF(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                    _ rotationConstant: UInt8, _ backColor: UnsafePointer<Float>,
                                    _ flags: vImage_Flags) -> vImage_Error {
    Geometry.rotate90(plane(src), plane(dest), rotation: rotationConstant, Geometry.Format(.float, 4), color: UnsafeRawPointer(backColor))
}

@c @implementation
public func vImageScale_PlanarF(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                _ tempBuffer: UnsafeMutableRawPointer!, _ flags: vImage_Flags) -> vImage_Error {
    Geometry.scale(plane(src), plane(dest), Geometry.Format(.float, 1), flags: flags)
}

@c @implementation
public func vImageScale_Planar16U(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                  _ tempBuffer: UnsafeMutableRawPointer!, _ flags: vImage_Flags) -> vImage_Error {
    Geometry.scale(plane(src), plane(dest), Geometry.Format(.word, 1), flags: flags)
}

@c @implementation
public func vImageScale_Planar16F(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                  _ tempBuffer: UnsafeMutableRawPointer!, _ flags: vImage_Flags) -> vImage_Error {
    Geometry.scale(plane(src), plane(dest), Geometry.Format(.half, 1), flags: flags)
}

@c @implementation
public func vImageScale_CbCr8(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                              _ tempBuffer: UnsafeMutableRawPointer!, _ flags: vImage_Flags) -> vImage_Error {
    Geometry.scale(plane(src), plane(dest), Geometry.Format(.byte, 2), flags: flags)
}

@c @implementation
public func vImageScale_CbCr16U(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                _ tempBuffer: UnsafeMutableRawPointer!, _ flags: vImage_Flags) -> vImage_Error {
    Geometry.scale(plane(src), plane(dest), Geometry.Format(.word, 2), flags: flags)
}

@c @implementation
public func vImageScale_CbCr16F(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                _ tempBuffer: UnsafeMutableRawPointer!, _ flags: vImage_Flags) -> vImage_Error {
    Geometry.scale(plane(src), plane(dest), Geometry.Format(.half, 2), flags: flags)
}

@c @implementation
public func vImageScale_ARGB16U(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                _ tempBuffer: UnsafeMutableRawPointer!, _ flags: vImage_Flags) -> vImage_Error {
    Geometry.scale(plane(src), plane(dest), Geometry.Format(.word, 4), flags: flags)
}

@c @implementation
public func vImageScale_ARGB16F(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                _ tempBuffer: UnsafeMutableRawPointer!, _ flags: vImage_Flags) -> vImage_Error {
    Geometry.scale(plane(src), plane(dest), Geometry.Format(.half, 4), flags: flags)
}

@c @implementation
public func vImageScale_ARGBFFFF(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                 _ tempBuffer: UnsafeMutableRawPointer!, _ flags: vImage_Flags) -> vImage_Error {
    Geometry.scale(plane(src), plane(dest), Geometry.Format(.float, 4), flags: flags)
}

@c @implementation
public func vImageAffineWarpCG_Planar8(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                       _ tempBuffer: UnsafeMutableRawPointer!,
                                       _ transform: UnsafePointer<vImage_CGAffineTransform>, _ backColor: Pixel_8,
                                       _ flags: vImage_Flags) -> vImage_Error {
    guard let transform = optional(transform) else { return Failure.nullPointerArgument }
    return withUnsafeBytes(of: backColor) { color in
        Geometry.warp(plane(src), plane(dest), Geometry.Format(.byte, 1), affine(transform), color: color.baseAddress, flags: flags)
    }
}

@c @implementation
public func vImageAffineWarpCG_PlanarF(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                       _ tempBuffer: UnsafeMutableRawPointer!,
                                       _ transform: UnsafePointer<vImage_CGAffineTransform>, _ backColor: Pixel_F,
                                       _ flags: vImage_Flags) -> vImage_Error {
    guard let transform = optional(transform) else { return Failure.nullPointerArgument }
    return withUnsafeBytes(of: backColor) { color in
        Geometry.warp(plane(src), plane(dest), Geometry.Format(.float, 1), affine(transform), color: color.baseAddress, flags: flags)
    }
}

@c @implementation
public func vImageAffineWarpCG_ARGB8888(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                        _ tempBuffer: UnsafeMutableRawPointer!,
                                        _ transform: UnsafePointer<vImage_CGAffineTransform>,
                                        _ backColor: UnsafePointer<UInt8>!, _ flags: vImage_Flags) -> vImage_Error {
    guard let transform = optional(transform) else { return Failure.nullPointerArgument }
    return Geometry.warp(plane(src), plane(dest), Geometry.Format(.byte, 4), affine(transform), color: UnsafeRawPointer(backColor), flags: flags)
}

@c @implementation
public func vImageAffineWarpCG_ARGB16U(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                       _ tempBuffer: UnsafeMutableRawPointer!,
                                       _ transform: UnsafePointer<vImage_CGAffineTransform>,
                                       _ backColor: UnsafePointer<UInt16>!, _ flags: vImage_Flags) -> vImage_Error {
    guard let transform = optional(transform) else { return Failure.nullPointerArgument }
    return Geometry.warp(plane(src), plane(dest), Geometry.Format(.word, 4), affine(transform), color: UnsafeRawPointer(backColor), flags: flags)
}

@c @implementation
public func vImageAffineWarpCG_ARGBFFFF(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                        _ tempBuffer: UnsafeMutableRawPointer!,
                                        _ transform: UnsafePointer<vImage_CGAffineTransform>,
                                        _ backColor: UnsafePointer<Float>!, _ flags: vImage_Flags) -> vImage_Error {
    guard let transform = optional(transform) else { return Failure.nullPointerArgument }
    return Geometry.warp(plane(src), plane(dest), Geometry.Format(.float, 4), affine(transform), color: UnsafeRawPointer(backColor), flags: flags)
}

@c @implementation
public func vImageAffineWarpD_Planar16F(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                        _ tempBuffer: UnsafeMutableRawPointer!,
                                        _ transform: UnsafePointer<vImage_AffineTransform_Double>, _ backColor: Pixel_16F,
                                        _ flags: vImage_Flags) -> vImage_Error {
    guard let transform = optional(transform) else { return Failure.nullPointerArgument }
    return withUnsafeBytes(of: backColor) { color in
        Geometry.warp(plane(src), plane(dest), Geometry.Format(.half, 1), affine(transform), color: color.baseAddress, flags: flags)
    }
}

@c @implementation
public func vImageAffineWarpD_CbCr16F(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                      _ tempBuffer: UnsafeMutableRawPointer!,
                                      _ transform: UnsafePointer<vImage_AffineTransform_Double>,
                                      _ backColor: UnsafePointer<UInt16>!, _ flags: vImage_Flags) -> vImage_Error {
    guard let transform = optional(transform) else { return Failure.nullPointerArgument }
    return Geometry.warp(plane(src), plane(dest), Geometry.Format(.half, 2), affine(transform), color: UnsafeRawPointer(backColor), flags: flags)
}

@c @implementation
public func vImageAffineWarpD_ARGB16F(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                      _ tempBuffer: UnsafeMutableRawPointer!,
                                      _ transform: UnsafePointer<vImage_AffineTransform_Double>,
                                      _ backColor: UnsafePointer<UInt16>!, _ flags: vImage_Flags) -> vImage_Error {
    guard let transform = optional(transform) else { return Failure.nullPointerArgument }
    return Geometry.warp(plane(src), plane(dest), Geometry.Format(.half, 4), affine(transform), color: UnsafeRawPointer(backColor), flags: flags)
}

@c @implementation
public func vImageRotate_Planar8(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                 _ tempBuffer: UnsafeMutableRawPointer!, _ angleInRadians: Float, _ backColor: Pixel_8,
                                 _ flags: vImage_Flags) -> vImage_Error {
    withUnsafeBytes(of: backColor) { color in
        Geometry.rotate(plane(src), plane(dest), angle: angleInRadians, Geometry.Format(.byte, 1), color: color.baseAddress, flags: flags)
    }
}

@c @implementation
public func vImageRotate_PlanarF(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                 _ tempBuffer: UnsafeMutableRawPointer!, _ angleInRadians: Float, _ backColor: Pixel_F,
                                 _ flags: vImage_Flags) -> vImage_Error {
    withUnsafeBytes(of: backColor) { color in
        Geometry.rotate(plane(src), plane(dest), angle: angleInRadians, Geometry.Format(.float, 1), color: color.baseAddress, flags: flags)
    }
}

@c @implementation
public func vImageRotate_Planar16F(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                   _ tempBuffer: UnsafeMutableRawPointer!, _ angleInRadians: Float, _ backColor: Pixel_16F,
                                   _ flags: vImage_Flags) -> vImage_Error {
    withUnsafeBytes(of: backColor) { color in
        Geometry.rotate(plane(src), plane(dest), angle: angleInRadians, Geometry.Format(.half, 1), color: color.baseAddress, flags: flags)
    }
}

@c @implementation
public func vImageRotate_CbCr16F(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                 _ tempBuffer: UnsafeMutableRawPointer!, _ angleInRadians: Float,
                                 _ backColor: UnsafePointer<UInt16>!, _ flags: vImage_Flags) -> vImage_Error {
    Geometry.rotate(plane(src), plane(dest), angle: angleInRadians, Geometry.Format(.half, 2), color: UnsafeRawPointer(backColor), flags: flags)
}

@c @implementation
public func vImageRotate_ARGB8888(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                  _ tempBuffer: UnsafeMutableRawPointer!, _ angleInRadians: Float,
                                  _ backColor: UnsafePointer<UInt8>!, _ flags: vImage_Flags) -> vImage_Error {
    Geometry.rotate(plane(src), plane(dest), angle: angleInRadians, Geometry.Format(.byte, 4), color: UnsafeRawPointer(backColor), flags: flags)
}

@c @implementation
public func vImageRotate_ARGB16U(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                 _ tempBuffer: UnsafeMutableRawPointer!, _ angleInRadians: Float,
                                 _ backColor: UnsafePointer<UInt16>!, _ flags: vImage_Flags) -> vImage_Error {
    Geometry.rotate(plane(src), plane(dest), angle: angleInRadians, Geometry.Format(.word, 4), color: UnsafeRawPointer(backColor), flags: flags)
}

@c @implementation
public func vImageRotate_ARGB16F(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                 _ tempBuffer: UnsafeMutableRawPointer!, _ angleInRadians: Float,
                                 _ backColor: UnsafePointer<UInt16>!, _ flags: vImage_Flags) -> vImage_Error {
    Geometry.rotate(plane(src), plane(dest), angle: angleInRadians, Geometry.Format(.half, 4), color: UnsafeRawPointer(backColor), flags: flags)
}

@c @implementation
public func vImageRotate_ARGBFFFF(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                  _ tempBuffer: UnsafeMutableRawPointer!, _ angleInRadians: Float,
                                  _ backColor: UnsafePointer<Float>!, _ flags: vImage_Flags) -> vImage_Error {
    Geometry.rotate(plane(src), plane(dest), angle: angleInRadians, Geometry.Format(.float, 4), color: UnsafeRawPointer(backColor), flags: flags)
}

@c @implementation
public func vImageHorizontalShearD_Planar8(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                           _ srcOffsetToROI_X: vImagePixelCount, _ srcOffsetToROI_Y: vImagePixelCount,
                                           _ xTranslate: Double, _ shearSlope: Double, _ filter: ResamplingFilter!,
                                           _ backColor: Pixel_8, _ flags: vImage_Flags) -> vImage_Error {
    withUnsafeBytes(of: backColor) { color in
        Geometry.shear(plane(src), plane(dest), offsetX: Int(bitPattern: srcOffsetToROI_X), offsetY: Int(bitPattern: srcOffsetToROI_Y), translate: xTranslate,
                       slope: shearSlope, hasFilter: filter != nil, Geometry.Format(.byte, 1), color: color.baseAddress, flags: flags, horizontal: true)
    }
}

@c @implementation
public func vImageVerticalShearD_Planar8(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                         _ srcOffsetToROI_X: vImagePixelCount, _ srcOffsetToROI_Y: vImagePixelCount,
                                         _ yTranslate: Double, _ shearSlope: Double, _ filter: ResamplingFilter!,
                                         _ backColor: Pixel_8, _ flags: vImage_Flags) -> vImage_Error {
    withUnsafeBytes(of: backColor) { color in
        Geometry.shear(plane(src), plane(dest), offsetX: Int(bitPattern: srcOffsetToROI_X), offsetY: Int(bitPattern: srcOffsetToROI_Y), translate: yTranslate,
                       slope: shearSlope, hasFilter: filter != nil, Geometry.Format(.byte, 1), color: color.baseAddress, flags: flags, horizontal: false)
    }
}

@c @implementation
public func vImageHorizontalShearD_PlanarF(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                           _ srcOffsetToROI_X: vImagePixelCount, _ srcOffsetToROI_Y: vImagePixelCount,
                                           _ xTranslate: Double, _ shearSlope: Double, _ filter: ResamplingFilter!,
                                           _ backColor: Pixel_F, _ flags: vImage_Flags) -> vImage_Error {
    withUnsafeBytes(of: backColor) { color in
        Geometry.shear(plane(src), plane(dest), offsetX: Int(bitPattern: srcOffsetToROI_X), offsetY: Int(bitPattern: srcOffsetToROI_Y), translate: xTranslate,
                       slope: shearSlope, hasFilter: filter != nil, Geometry.Format(.float, 1), color: color.baseAddress, flags: flags, horizontal: true)
    }
}

@c @implementation
public func vImageVerticalShearD_PlanarF(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                         _ srcOffsetToROI_X: vImagePixelCount, _ srcOffsetToROI_Y: vImagePixelCount,
                                         _ yTranslate: Double, _ shearSlope: Double, _ filter: ResamplingFilter!,
                                         _ backColor: Pixel_F, _ flags: vImage_Flags) -> vImage_Error {
    withUnsafeBytes(of: backColor) { color in
        Geometry.shear(plane(src), plane(dest), offsetX: Int(bitPattern: srcOffsetToROI_X), offsetY: Int(bitPattern: srcOffsetToROI_Y), translate: yTranslate,
                       slope: shearSlope, hasFilter: filter != nil, Geometry.Format(.float, 1), color: color.baseAddress, flags: flags, horizontal: false)
    }
}

@c @implementation
public func vImageHorizontalShearD_Planar16F(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                             _ srcOffsetToROI_X: vImagePixelCount, _ srcOffsetToROI_Y: vImagePixelCount,
                                             _ xTranslate: Double, _ shearSlope: Double, _ filter: ResamplingFilter!,
                                             _ backColor: Pixel_16F, _ flags: vImage_Flags) -> vImage_Error {
    withUnsafeBytes(of: backColor) { color in
        Geometry.shear(plane(src), plane(dest), offsetX: Int(bitPattern: srcOffsetToROI_X), offsetY: Int(bitPattern: srcOffsetToROI_Y), translate: xTranslate,
                       slope: shearSlope, hasFilter: filter != nil, Geometry.Format(.half, 1), color: color.baseAddress, flags: flags, horizontal: true)
    }
}

@c @implementation
public func vImageVerticalShearD_Planar16F(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                           _ srcOffsetToROI_X: vImagePixelCount, _ srcOffsetToROI_Y: vImagePixelCount,
                                           _ yTranslate: Double, _ shearSlope: Double, _ filter: ResamplingFilter!,
                                           _ backColor: Pixel_16F, _ flags: vImage_Flags) -> vImage_Error {
    withUnsafeBytes(of: backColor) { color in
        Geometry.shear(plane(src), plane(dest), offsetX: Int(bitPattern: srcOffsetToROI_X), offsetY: Int(bitPattern: srcOffsetToROI_Y), translate: yTranslate,
                       slope: shearSlope, hasFilter: filter != nil, Geometry.Format(.half, 1), color: color.baseAddress, flags: flags, horizontal: false)
    }
}

@c @implementation
public func vImageHorizontalShearD_CbCr16F(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                           _ srcOffsetToROI_X: vImagePixelCount, _ srcOffsetToROI_Y: vImagePixelCount,
                                           _ xTranslate: Double, _ shearSlope: Double, _ filter: ResamplingFilter!,
                                           _ backColor: UnsafePointer<UInt16>!, _ flags: vImage_Flags) -> vImage_Error {
    Geometry.shear(plane(src), plane(dest), offsetX: Int(bitPattern: srcOffsetToROI_X), offsetY: Int(bitPattern: srcOffsetToROI_Y), translate: xTranslate,
                       slope: shearSlope, hasFilter: filter != nil, Geometry.Format(.half, 2), color: UnsafeRawPointer(backColor), flags: flags, horizontal: true)
}

@c @implementation
public func vImageVerticalShearD_CbCr16F(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                         _ srcOffsetToROI_X: vImagePixelCount, _ srcOffsetToROI_Y: vImagePixelCount,
                                         _ yTranslate: Double, _ shearSlope: Double, _ filter: ResamplingFilter!,
                                         _ backColor: UnsafePointer<UInt16>!, _ flags: vImage_Flags) -> vImage_Error {
    Geometry.shear(plane(src), plane(dest), offsetX: Int(bitPattern: srcOffsetToROI_X), offsetY: Int(bitPattern: srcOffsetToROI_Y), translate: yTranslate,
                       slope: shearSlope, hasFilter: filter != nil, Geometry.Format(.half, 2), color: UnsafeRawPointer(backColor), flags: flags, horizontal: false)
}

@c @implementation
public func vImageHorizontalShearD_CbCr16U(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                           _ srcOffsetToROI_X: vImagePixelCount, _ srcOffsetToROI_Y: vImagePixelCount,
                                           _ xTranslate: Double, _ shearSlope: Double, _ filter: ResamplingFilter!,
                                           _ backColor: UnsafePointer<UInt16>!, _ flags: vImage_Flags) -> vImage_Error {
    Geometry.shear(plane(src), plane(dest), offsetX: Int(bitPattern: srcOffsetToROI_X), offsetY: Int(bitPattern: srcOffsetToROI_Y), translate: xTranslate,
                       slope: shearSlope, hasFilter: filter != nil, Geometry.Format(.word, 2), color: UnsafeRawPointer(backColor), flags: flags, horizontal: true)
}

@c @implementation
public func vImageVerticalShearD_CbCr16U(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                         _ srcOffsetToROI_X: vImagePixelCount, _ srcOffsetToROI_Y: vImagePixelCount,
                                         _ yTranslate: Double, _ shearSlope: Double, _ filter: ResamplingFilter!,
                                         _ backColor: UnsafePointer<UInt16>!, _ flags: vImage_Flags) -> vImage_Error {
    Geometry.shear(plane(src), plane(dest), offsetX: Int(bitPattern: srcOffsetToROI_X), offsetY: Int(bitPattern: srcOffsetToROI_Y), translate: yTranslate,
                       slope: shearSlope, hasFilter: filter != nil, Geometry.Format(.word, 2), color: UnsafeRawPointer(backColor), flags: flags, horizontal: false)
}

@c @implementation
public func vImageHorizontalShearD_ARGB8888(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                            _ srcOffsetToROI_X: vImagePixelCount, _ srcOffsetToROI_Y: vImagePixelCount,
                                            _ xTranslate: Double, _ shearSlope: Double, _ filter: ResamplingFilter!,
                                            _ backColor: UnsafePointer<UInt8>!, _ flags: vImage_Flags) -> vImage_Error {
    Geometry.shear(plane(src), plane(dest), offsetX: Int(bitPattern: srcOffsetToROI_X), offsetY: Int(bitPattern: srcOffsetToROI_Y), translate: xTranslate,
                       slope: shearSlope, hasFilter: filter != nil, Geometry.Format(.byte, 4), color: UnsafeRawPointer(backColor), flags: flags, horizontal: true)
}

@c @implementation
public func vImageVerticalShearD_ARGB8888(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                          _ srcOffsetToROI_X: vImagePixelCount, _ srcOffsetToROI_Y: vImagePixelCount,
                                          _ yTranslate: Double, _ shearSlope: Double, _ filter: ResamplingFilter!,
                                          _ backColor: UnsafePointer<UInt8>!, _ flags: vImage_Flags) -> vImage_Error {
    Geometry.shear(plane(src), plane(dest), offsetX: Int(bitPattern: srcOffsetToROI_X), offsetY: Int(bitPattern: srcOffsetToROI_Y), translate: yTranslate,
                       slope: shearSlope, hasFilter: filter != nil, Geometry.Format(.byte, 4), color: UnsafeRawPointer(backColor), flags: flags, horizontal: false)
}

@c @implementation
public func vImageHorizontalShearD_ARGB16U(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                           _ srcOffsetToROI_X: vImagePixelCount, _ srcOffsetToROI_Y: vImagePixelCount,
                                           _ xTranslate: Double, _ shearSlope: Double, _ filter: ResamplingFilter!,
                                           _ backColor: UnsafePointer<UInt16>!, _ flags: vImage_Flags) -> vImage_Error {
    Geometry.shear(plane(src), plane(dest), offsetX: Int(bitPattern: srcOffsetToROI_X), offsetY: Int(bitPattern: srcOffsetToROI_Y), translate: xTranslate,
                       slope: shearSlope, hasFilter: filter != nil, Geometry.Format(.word, 4), color: UnsafeRawPointer(backColor), flags: flags, horizontal: true)
}

@c @implementation
public func vImageVerticalShearD_ARGB16U(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                         _ srcOffsetToROI_X: vImagePixelCount, _ srcOffsetToROI_Y: vImagePixelCount,
                                         _ yTranslate: Double, _ shearSlope: Double, _ filter: ResamplingFilter!,
                                         _ backColor: UnsafePointer<UInt16>!, _ flags: vImage_Flags) -> vImage_Error {
    Geometry.shear(plane(src), plane(dest), offsetX: Int(bitPattern: srcOffsetToROI_X), offsetY: Int(bitPattern: srcOffsetToROI_Y), translate: yTranslate,
                       slope: shearSlope, hasFilter: filter != nil, Geometry.Format(.word, 4), color: UnsafeRawPointer(backColor), flags: flags, horizontal: false)
}

@c @implementation
public func vImageHorizontalShearD_ARGB16F(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                           _ srcOffsetToROI_X: vImagePixelCount, _ srcOffsetToROI_Y: vImagePixelCount,
                                           _ xTranslate: Double, _ shearSlope: Double, _ filter: ResamplingFilter!,
                                           _ backColor: UnsafePointer<UInt16>!, _ flags: vImage_Flags) -> vImage_Error {
    Geometry.shear(plane(src), plane(dest), offsetX: Int(bitPattern: srcOffsetToROI_X), offsetY: Int(bitPattern: srcOffsetToROI_Y), translate: xTranslate,
                       slope: shearSlope, hasFilter: filter != nil, Geometry.Format(.half, 4), color: UnsafeRawPointer(backColor), flags: flags, horizontal: true)
}

@c @implementation
public func vImageVerticalShearD_ARGB16F(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                         _ srcOffsetToROI_X: vImagePixelCount, _ srcOffsetToROI_Y: vImagePixelCount,
                                         _ yTranslate: Double, _ shearSlope: Double, _ filter: ResamplingFilter!,
                                         _ backColor: UnsafePointer<UInt16>!, _ flags: vImage_Flags) -> vImage_Error {
    Geometry.shear(plane(src), plane(dest), offsetX: Int(bitPattern: srcOffsetToROI_X), offsetY: Int(bitPattern: srcOffsetToROI_Y), translate: yTranslate,
                       slope: shearSlope, hasFilter: filter != nil, Geometry.Format(.half, 4), color: UnsafeRawPointer(backColor), flags: flags, horizontal: false)
}

@c @implementation
public func vImageHorizontalShearD_ARGBFFFF(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                            _ srcOffsetToROI_X: vImagePixelCount, _ srcOffsetToROI_Y: vImagePixelCount,
                                            _ xTranslate: Double, _ shearSlope: Double, _ filter: ResamplingFilter!,
                                            _ backColor: UnsafePointer<Float>!, _ flags: vImage_Flags) -> vImage_Error {
    Geometry.shear(plane(src), plane(dest), offsetX: Int(bitPattern: srcOffsetToROI_X), offsetY: Int(bitPattern: srcOffsetToROI_Y), translate: xTranslate,
                       slope: shearSlope, hasFilter: filter != nil, Geometry.Format(.float, 4), color: UnsafeRawPointer(backColor), flags: flags, horizontal: true)
}

@c @implementation
public func vImageVerticalShearD_ARGBFFFF(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                          _ srcOffsetToROI_X: vImagePixelCount, _ srcOffsetToROI_Y: vImagePixelCount,
                                          _ yTranslate: Double, _ shearSlope: Double, _ filter: ResamplingFilter!,
                                          _ backColor: UnsafePointer<Float>!, _ flags: vImage_Flags) -> vImage_Error {
    Geometry.shear(plane(src), plane(dest), offsetX: Int(bitPattern: srcOffsetToROI_X), offsetY: Int(bitPattern: srcOffsetToROI_Y), translate: yTranslate,
                       slope: shearSlope, hasFilter: filter != nil, Geometry.Format(.float, 4), color: UnsafeRawPointer(backColor), flags: flags, horizontal: false)
}

@c @implementation
public func vImageHorizontalShear_CbCr8(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                        _ srcOffsetToROI_X: vImagePixelCount, _ srcOffsetToROI_Y: vImagePixelCount,
                                        _ xTranslate: Float, _ shearSlope: Float, _ filter: ResamplingFilter!,
                                        _ backColor: UnsafePointer<UInt8>!, _ flags: vImage_Flags) -> vImage_Error {
    Geometry.shear(plane(src), plane(dest), offsetX: Int(bitPattern: srcOffsetToROI_X), offsetY: Int(bitPattern: srcOffsetToROI_Y), translate: Double(xTranslate),
                       slope: Double(shearSlope), hasFilter: filter != nil, Geometry.Format(.byte, 2), color: UnsafeRawPointer(backColor), flags: flags, horizontal: true)
}

@c @implementation
public func vImageVerticalShear_CbCr8(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                      _ srcOffsetToROI_X: vImagePixelCount, _ srcOffsetToROI_Y: vImagePixelCount,
                                      _ yTranslate: Float, _ shearSlope: Float, _ filter: ResamplingFilter!,
                                      _ backColor: UnsafePointer<UInt8>!, _ flags: vImage_Flags) -> vImage_Error {
    Geometry.shear(plane(src), plane(dest), offsetX: Int(bitPattern: srcOffsetToROI_X), offsetY: Int(bitPattern: srcOffsetToROI_Y), translate: Double(yTranslate),
                       slope: Double(shearSlope), hasFilter: filter != nil, Geometry.Format(.byte, 2), color: UnsafeRawPointer(backColor), flags: flags, horizontal: false)
}

@c @implementation
public func vImageHorizontalShear_Planar16U(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                            _ srcOffsetToROI_X: vImagePixelCount, _ srcOffsetToROI_Y: vImagePixelCount,
                                            _ xTranslate: Float, _ shearSlope: Float, _ filter: ResamplingFilter!,
                                            _ backColor: Pixel_16U, _ flags: vImage_Flags) -> vImage_Error {
    withUnsafeBytes(of: backColor) { color in
        Geometry.shear(plane(src), plane(dest), offsetX: Int(bitPattern: srcOffsetToROI_X), offsetY: Int(bitPattern: srcOffsetToROI_Y), translate: Double(xTranslate),
                       slope: Double(shearSlope), hasFilter: filter != nil, Geometry.Format(.word, 1), color: color.baseAddress, flags: flags, horizontal: true)
    }
}

@c @implementation
public func vImageVerticalShear_Planar16U(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                          _ srcOffsetToROI_X: vImagePixelCount, _ srcOffsetToROI_Y: vImagePixelCount,
                                          _ yTranslate: Float, _ shearSlope: Float, _ filter: ResamplingFilter!,
                                          _ backColor: Pixel_16U, _ flags: vImage_Flags) -> vImage_Error {
    withUnsafeBytes(of: backColor) { color in
        Geometry.shear(plane(src), plane(dest), offsetX: Int(bitPattern: srcOffsetToROI_X), offsetY: Int(bitPattern: srcOffsetToROI_Y), translate: Double(yTranslate),
                       slope: Double(shearSlope), hasFilter: filter != nil, Geometry.Format(.word, 1), color: color.baseAddress, flags: flags, horizontal: false)
    }
}

@c @implementation
public func vImagePerspectiveWarp_Planar8(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                          _ tempBuffer: UnsafeMutableRawPointer!,
                                          _ transform: UnsafePointer<vImage_PerpsectiveTransform>,
                                          _ interpolation: vImage_WarpInterpolation, _ backColor: Pixel_8,
                                          _ flags: vImage_Flags) -> vImage_Error {
    withUnsafeBytes(of: backColor) { color in
        Geometry.warp(plane(src), plane(dest), perspective: optional(transform).map { UnsafeRawPointer($0).assumingMemoryBound(to: Float.self) },
                      interpolation: interpolation, Geometry.Format(.byte, 1), color: color.baseAddress, flags: flags)
    }
}

@c @implementation
public func vImagePerspectiveWarp_Planar16U(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                            _ tempBuffer: UnsafeMutableRawPointer!,
                                            _ transform: UnsafePointer<vImage_PerpsectiveTransform>,
                                            _ interpolation: vImage_WarpInterpolation, _ backColor: Pixel_16U,
                                            _ flags: vImage_Flags) -> vImage_Error {
    withUnsafeBytes(of: backColor) { color in
        Geometry.warp(plane(src), plane(dest), perspective: optional(transform).map { UnsafeRawPointer($0).assumingMemoryBound(to: Float.self) },
                      interpolation: interpolation, Geometry.Format(.word, 1), color: color.baseAddress, flags: flags)
    }
}

@c @implementation
public func vImagePerspectiveWarp_Planar16F(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                            _ tempBuffer: UnsafeMutableRawPointer!,
                                            _ transform: UnsafePointer<vImage_PerpsectiveTransform>,
                                            _ interpolation: vImage_WarpInterpolation, _ backColor: Pixel_16F,
                                            _ flags: vImage_Flags) -> vImage_Error {
    withUnsafeBytes(of: backColor) { color in
        Geometry.warp(plane(src), plane(dest), perspective: optional(transform).map { UnsafeRawPointer($0).assumingMemoryBound(to: Float.self) },
                      interpolation: interpolation, Geometry.Format(.half, 1), color: color.baseAddress, flags: flags)
    }
}

@c @implementation
public func vImagePerspectiveWarp_ARGB8888(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                           _ tempBuffer: UnsafeMutableRawPointer!,
                                           _ transform: UnsafePointer<vImage_PerpsectiveTransform>,
                                           _ interpolation: vImage_WarpInterpolation,
                                           _ backColor: UnsafeMutablePointer<UInt8>!,
                                           _ flags: vImage_Flags) -> vImage_Error {
    Geometry.warp(plane(src), plane(dest), perspective: optional(transform).map { UnsafeRawPointer($0).assumingMemoryBound(to: Float.self) },
                      interpolation: interpolation, Geometry.Format(.byte, 4), color: UnsafeRawPointer(backColor), flags: flags)
}

@c @implementation
public func vImagePerspectiveWarp_ARGB16U(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                          _ tempBuffer: UnsafeMutableRawPointer!,
                                          _ transform: UnsafePointer<vImage_PerpsectiveTransform>,
                                          _ interpolation: vImage_WarpInterpolation,
                                          _ backColor: UnsafeMutablePointer<UInt16>!,
                                          _ flags: vImage_Flags) -> vImage_Error {
    Geometry.warp(plane(src), plane(dest), perspective: optional(transform).map { UnsafeRawPointer($0).assumingMemoryBound(to: Float.self) },
                      interpolation: interpolation, Geometry.Format(.word, 4), color: UnsafeRawPointer(backColor), flags: flags)
}

@c @implementation
public func vImagePerspectiveWarp_ARGB16F(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                          _ tempBuffer: UnsafeMutableRawPointer!,
                                          _ transform: UnsafePointer<vImage_PerpsectiveTransform>,
                                          _ interpolation: vImage_WarpInterpolation,
                                          _ backColor: UnsafeMutablePointer<UInt16>!,
                                          _ flags: vImage_Flags) -> vImage_Error {
    Geometry.warp(plane(src), plane(dest), perspective: optional(transform).map { UnsafeRawPointer($0).assumingMemoryBound(to: Float.self) },
                      interpolation: interpolation, Geometry.Format(.half, 4), color: UnsafeRawPointer(backColor), flags: flags)
}
