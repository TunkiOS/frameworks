import vImagePrivate

@c @implementation
public func vImageConvert_Planar8toPlanarF(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                           _ maxFloat: Pixel_F, _ minFloat: Pixel_F,
                                           _ flags: vImage_Flags) -> vImage_Error {
    Conversion.planar8ToF(plane(src), plane(dest), max: maxFloat, min: minFloat)
}

@c @implementation
public func vImageConvert_PlanarFtoPlanar8(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                           _ maxFloat: Pixel_F, _ minFloat: Pixel_F,
                                           _ flags: vImage_Flags) -> vImage_Error {
    Conversion.planarFTo8(plane(src), plane(dest), max: maxFloat, min: minFloat)
}

@c @implementation
public func vImageConvert_Planar8To16U(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                       _ flags: vImage_Flags) -> vImage_Error {
    Conversion.planar8To16U(plane(src), plane(dest))
}

@c @implementation
public func vImageConvert_16UToPlanar8(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                       _ flags: vImage_Flags) -> vImage_Error {
    Conversion.planar16UTo8(plane(src), plane(dest))
}

@c @implementation
public func vImageConvert_16UToF(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                 _ offset: Float, _ scale: Float, _ flags: vImage_Flags) -> vImage_Error {
    Conversion.planar16UToF(plane(src), plane(dest), offset: offset, scale: scale)
}

@c @implementation
public func vImageConvert_FTo16U(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                 _ offset: Float, _ scale: Float, _ flags: vImage_Flags) -> vImage_Error {
    Conversion.planarFTo16U(plane(src), plane(dest), offset: offset, scale: scale)
}

@c @implementation
public func vImageConvert_Planar16FtoPlanarF(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                             _ flags: vImage_Flags) -> vImage_Error {
    Conversion.planar16FToF(plane(src), plane(dest))
}

@c @implementation
public func vImageConvert_PlanarFtoPlanar16F(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                             _ flags: vImage_Flags) -> vImage_Error {
    Conversion.planarFTo16F(plane(src), plane(dest))
}

@c @implementation
public func vImageConvert_Planar16FtoPlanar8(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                             _ flags: vImage_Flags) -> vImage_Error {
    Conversion.planar16FTo8(plane(src), plane(dest))
}

@c @implementation
public func vImageConvert_Planar8toPlanar16F(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                             _ flags: vImage_Flags) -> vImage_Error {
    Conversion.planar8To16F(plane(src), plane(dest))
}

@c @implementation
public func vImageConvert_16Fto16U(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                   _ flags: vImage_Flags) -> vImage_Error {
    Conversion.planar16FTo16U(plane(src), plane(dest))
}

@c @implementation
public func vImageConvert_16Uto16F(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                   _ flags: vImage_Flags) -> vImage_Error {
    Conversion.planar16UTo16F(plane(src), plane(dest))
}

@c @implementation
public func vImageClip_PlanarF(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                               _ maxFloat: Pixel_F, _ minFloat: Pixel_F, _ flags: vImage_Flags) -> vImage_Error {
    Conversion.clip(plane(src), plane(dest), max: maxFloat, min: minFloat)
}

@c @implementation
public func vImageConvert_ARGBFFFFtoRGBFFF(_ src: UnsafePointer<vImage_Buffer>!, _ dest: UnsafePointer<vImage_Buffer>!,
                                           _ flags: vImage_Flags) -> vImage_Error {
    Conversion.dropFloatChannel(plane(src), plane(dest), skip: 0)
}

@c @implementation
public func vImageConvert_RGBAFFFFtoRGBFFF(_ src: UnsafePointer<vImage_Buffer>!, _ dest: UnsafePointer<vImage_Buffer>!,
                                           _ flags: vImage_Flags) -> vImage_Error {
    Conversion.dropFloatChannel(plane(src), plane(dest), skip: 3)
}

@c @implementation
public func vImageExtractChannel_ARGB8888(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                          _ channelIndex: Int, _ flags: vImage_Flags) -> vImage_Error {
    Conversion.extractChannel(plane(src), plane(dest), index: channelIndex, UInt8.self)
}

@c @implementation
public func vImageExtractChannel_ARGB16U(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                         _ channelIndex: Int, _ flags: vImage_Flags) -> vImage_Error {
    Conversion.extractChannel(plane(src), plane(dest), index: channelIndex, UInt16.self)
}

@c @implementation
public func vImageExtractChannel_ARGBFFFF(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                          _ channelIndex: Int, _ flags: vImage_Flags) -> vImage_Error {
    Conversion.extractChannel(plane(src), plane(dest), index: channelIndex, Float.self)
}

@c @implementation
public func vImageOverwriteChannelsWithPixel_ARGB8888(_ the_pixel: UnsafePointer<UInt8>!,
                                                      _ src: UnsafePointer<vImage_Buffer>,
                                                      _ dest: UnsafePointer<vImage_Buffer>, _ copyMask: UInt8,
                                                      _ flags: vImage_Flags) -> vImage_Error {
    Conversion.overwriteChannels(pixel: the_pixel, plane(src), plane(dest), mask: copyMask)
}

@c @implementation
public func vImageOverwriteChannelsWithPixel_ARGB16U(_ the_pixel: UnsafePointer<UInt16>!,
                                                     _ src: UnsafePointer<vImage_Buffer>,
                                                     _ dest: UnsafePointer<vImage_Buffer>, _ copyMask: UInt8,
                                                     _ flags: vImage_Flags) -> vImage_Error {
    Conversion.overwriteChannels(pixel: the_pixel, plane(src), plane(dest), mask: copyMask)
}

@c @implementation
public func vImageOverwriteChannelsWithPixel_ARGBFFFF(_ the_pixel: UnsafePointer<Float>!,
                                                      _ src: UnsafePointer<vImage_Buffer>,
                                                      _ dest: UnsafePointer<vImage_Buffer>, _ copyMask: UInt8,
                                                      _ flags: vImage_Flags) -> vImage_Error {
    Conversion.overwriteChannels(pixel: the_pixel, plane(src), plane(dest), mask: copyMask)
}

@c @implementation
public func vImageOverwriteChannelsWithScalar_ARGBFFFF(_ scalar: Pixel_F, _ src: UnsafePointer<vImage_Buffer>,
                                                       _ dest: UnsafePointer<vImage_Buffer>, _ copyMask: UInt8,
                                                       _ flags: vImage_Flags) -> vImage_Error {
    Conversion.overwriteChannels(scalar: scalar, plane(src), plane(dest), mask: copyMask)
}

@c @implementation
public func vImageOverwriteChannelsWithScalar_Planar8(_ scalar: Pixel_8, _ dest: UnsafePointer<vImage_Buffer>,
                                                      _ flags: vImage_Flags) -> vImage_Error {
    Conversion.fill(plane(dest), scalar)
}

@c @implementation
public func vImageOverwriteChannelsWithScalar_Planar16F(_ scalar: Pixel_16F, _ dest: UnsafePointer<vImage_Buffer>,
                                                        _ flags: vImage_Flags) -> vImage_Error {
    Conversion.fill(plane(dest), scalar)
}

@c @implementation
public func vImageOverwriteChannelsWithScalar_PlanarF(_ scalar: Pixel_F, _ dest: UnsafePointer<vImage_Buffer>,
                                                      _ flags: vImage_Flags) -> vImage_Error {
    Conversion.fill(plane(dest), scalar)
}

@c @implementation
public func vImageOverwriteChannels_ARGB8888(_ newSrc: UnsafePointer<vImage_Buffer>,
                                             _ origSrc: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                             _ copyMask: UInt8, _ flags: vImage_Flags) -> vImage_Error {
    Conversion.overwriteChannels(plane: plane(newSrc), plane(origSrc), plane(dest), mask: copyMask, UInt8.self)
}

@c @implementation
public func vImageOverwriteChannels_ARGBFFFF(_ newSrc: UnsafePointer<vImage_Buffer>,
                                             _ origSrc: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                             _ copyMask: UInt8, _ flags: vImage_Flags) -> vImage_Error {
    Conversion.overwriteChannels(plane: plane(newSrc), plane(origSrc), plane(dest), mask: copyMask, Float.self)
}

@c @implementation
public func vImageSelectChannels_ARGB8888(_ newSrc: UnsafePointer<vImage_Buffer>, _ origSrc: UnsafePointer<vImage_Buffer>,
                                          _ dest: UnsafePointer<vImage_Buffer>, _ copyMask: UInt8,
                                          _ flags: vImage_Flags) -> vImage_Error {
    Conversion.selectChannels(new: plane(newSrc), plane(origSrc), plane(dest), mask: copyMask, UInt8.self)
}

@c @implementation
public func vImageSelectChannels_ARGBFFFF(_ newSrc: UnsafePointer<vImage_Buffer>, _ origSrc: UnsafePointer<vImage_Buffer>,
                                          _ dest: UnsafePointer<vImage_Buffer>, _ copyMask: UInt8,
                                          _ flags: vImage_Flags) -> vImage_Error {
    Conversion.selectChannels(new: plane(newSrc), plane(origSrc), plane(dest), mask: copyMask, Float.self)
}

@c @implementation
public func vImagePermuteChannels_ARGB16U(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                          _ permuteMap: UnsafePointer<UInt8>, _ flags: vImage_Flags) -> vImage_Error {
    Conversion.permute(plane(src), plane(dest), map: permuteMap, UInt16.self)
}

@c @implementation
public func vImagePermuteChannels_ARGB16F(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                          _ permuteMap: UnsafePointer<UInt8>, _ flags: vImage_Flags) -> vImage_Error {
    Conversion.permute(plane(src), plane(dest), map: permuteMap, UInt16.self)
}

@c @implementation
public func vImagePermuteChannels_ARGBFFFF(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                           _ permuteMap: UnsafePointer<UInt8>, _ flags: vImage_Flags) -> vImage_Error {
    Conversion.permute(plane(src), plane(dest), map: permuteMap, Float.self)
}

@c @implementation
public func vImageFlatten_ARGB8888ToRGB888(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                           _ value2: UnsafePointer<UInt8>, _ value3: Bool,
                                           _ flags: vImage_Flags) -> vImage_Error {
    Conversion.flatten8(plane(src), plane(dest), background: value2, premultiplied: value3, alpha: 0)
}

@c @implementation
public func vImageFlatten_RGBA8888ToRGB888(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                           _ value2: UnsafePointer<UInt8>, _ value3: Bool,
                                           _ flags: vImage_Flags) -> vImage_Error {
    Conversion.flatten8(plane(src), plane(dest), background: value2, premultiplied: value3, alpha: 3)
}

@c @implementation
public func vImageFlatten_ARGBFFFFToRGBFFF(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                           _ value2: UnsafePointer<Float>, _ value3: Bool,
                                           _ flags: vImage_Flags) -> vImage_Error {
    Conversion.flattenF(plane(src), plane(dest), background: value2, premultiplied: value3, alpha: 0)
}

@c @implementation
public func vImageFlatten_RGBAFFFFToRGBFFF(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                           _ value2: UnsafePointer<Float>, _ value3: Bool,
                                           _ flags: vImage_Flags) -> vImage_Error {
    Conversion.flattenF(plane(src), plane(dest), background: value2, premultiplied: value3, alpha: 3)
}

@c @implementation
public func vImageLookupTable_Planar8toPlanar16(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                                _ table: UnsafePointer<Pixel_16U>, _ flags: vImage_Flags) -> vImage_Error {
    Conversion.lookup(plane(src), plane(dest), table: optional(table))
}

@c @implementation
public func vImageLookupTable_Planar8toPlanarF(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                               _ table: UnsafePointer<Pixel_F>, _ flags: vImage_Flags) -> vImage_Error {
    Conversion.lookup(plane(src), plane(dest), table: optional(table))
}

@c @implementation
public func vImageConvert_YpCbCrToARGB_GenerateConversion(_ matrix: UnsafePointer<vImage_YpCbCrToARGBMatrix>,
                                                          _ pixelRange: UnsafePointer<vImage_YpCbCrPixelRange>,
                                                          _ outInfo: UnsafeMutablePointer<vImage_YpCbCrToARGB>,
                                                          _ inYpCbCrType: vImageYpCbCrType, _ outARGBType: vImageARGBType,
                                                          _ flags: vImage_Flags) -> vImage_Error {
    guard let matrix = optional(matrix), let pixelRange = optional(pixelRange), let outInfo = optional(outInfo) else { return Failure.nullPointerArgument }
    guard outARGBType == kvImageARGB8888 else { return Failure.invalidParameter }
    let conversion = UnsafeRawPointer(matrix).withMemoryRebound(to: Float.self, capacity: 5) { matrix in
        UnsafeRawPointer(pixelRange).withMemoryRebound(to: Int32.self, capacity: 8) { range in
            Conversion.YpCbCrToRGB(matrix: matrix, range: range, sourceType: Int32(inYpCbCrType.rawValue), destType: Int32(outARGBType.rawValue))
        }
    }
    let bytes = UnsafeMutableRawPointer(outInfo)
    bytes.initializeMemory(as: UInt8.self, repeating: 0, count: MemoryLayout<vImage_YpCbCrToARGB>.size)
    bytes.storeBytes(of: conversion, as: Conversion.YpCbCrToRGB.self)
    return Failure.none
}

@c @implementation
public func vImageConvert_420Yp8_CbCr8ToARGB8888(_ srcYp: UnsafePointer<vImage_Buffer>,
                                                 _ srcCbCr: UnsafePointer<vImage_Buffer>,
                                                 _ dest: UnsafePointer<vImage_Buffer>,
                                                 _ info: UnsafePointer<vImage_YpCbCrToARGB>,
                                                 _ permuteMap: UnsafePointer<UInt8>!, _ alpha: UInt8,
                                                 _ flags: vImage_Flags) -> vImage_Error {
    guard let info = optional(info) else { return Failure.nullPointerArgument }
    let conversion = UnsafeRawPointer(info).loadUnaligned(as: Conversion.YpCbCrToRGB.self)
    return Conversion.ycbcr420ToARGB(luma: plane(srcYp), chroma: plane(srcCbCr), plane(dest), conversion, map: permuteMap, alpha: alpha)
}

@c @implementation
public func vImageConvert_ARGB1555toARGB8888(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                             _ flags: vImage_Flags) -> vImage_Error {
    Conversion.argb1555To8888(plane(src), plane(dest))
}

@c @implementation
public func vImageConvert_ARGB8888toARGB1555(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                             _ flags: vImage_Flags) -> vImage_Error {
    Conversion.argb8888To1555(plane(src), plane(dest))
}

@c @implementation
public func vImageConvert_RGB565toARGB8888(_ alpha: Pixel_8, _ src: UnsafePointer<vImage_Buffer>,
                                           _ dest: UnsafePointer<vImage_Buffer>, _ flags: vImage_Flags) -> vImage_Error {
    Conversion.rgb565To8888(alpha: alpha, plane(src), plane(dest), red: 1, green: 2, blue: 3, alphaAt: 0)
}

@c @implementation
public func vImageConvert_RGB565toRGBA8888(_ alpha: Pixel_8, _ src: UnsafePointer<vImage_Buffer>,
                                           _ dest: UnsafePointer<vImage_Buffer>, _ flags: vImage_Flags) -> vImage_Error {
    Conversion.rgb565To8888(alpha: alpha, plane(src), plane(dest), red: 0, green: 1, blue: 2, alphaAt: 3)
}

@c @implementation
public func vImageConvert_RGB565toBGRA8888(_ alpha: Pixel_8, _ src: UnsafePointer<vImage_Buffer>,
                                           _ dest: UnsafePointer<vImage_Buffer>, _ flags: vImage_Flags) -> vImage_Error {
    Conversion.rgb565To8888(alpha: alpha, plane(src), plane(dest), red: 2, green: 1, blue: 0, alphaAt: 3)
}

@c @implementation
public func vImageConvert_ARGB8888toRGB565(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                           _ flags: vImage_Flags) -> vImage_Error {
    Conversion.rgb565From8888(plane(src), plane(dest), red: 1, green: 2, blue: 3)
}

@c @implementation
public func vImageConvert_RGBA8888toRGB565(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                           _ flags: vImage_Flags) -> vImage_Error {
    Conversion.rgb565From8888(plane(src), plane(dest), red: 0, green: 1, blue: 2)
}

@c @implementation
public func vImageConvert_BGRA8888toRGB565(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                           _ flags: vImage_Flags) -> vImage_Error {
    Conversion.rgb565From8888(plane(src), plane(dest), red: 2, green: 1, blue: 0)
}

@c @implementation
public func vImageConvert_Planar1toPlanar8(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                           _ flags: vImage_Flags) -> vImage_Error {
    Conversion.expandPlanar(plane(src), plane(dest), bits: 1)
}

@c @implementation
public func vImageConvert_Planar2toPlanar8(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                           _ flags: vImage_Flags) -> vImage_Error {
    Conversion.expandPlanar(plane(src), plane(dest), bits: 2)
}

@c @implementation
public func vImageConvert_Planar4toPlanar8(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                           _ flags: vImage_Flags) -> vImage_Error {
    Conversion.expandPlanar(plane(src), plane(dest), bits: 4)
}
