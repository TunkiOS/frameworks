import vImagePrivate

@c @implementation
public func vImageBuffer_Init(_ buf: UnsafeMutablePointer<vImage_Buffer>, _ height: vImagePixelCount, _ width: vImagePixelCount,
                              _ pixelBits: UInt32, _ flags: vImage_Flags) -> vImage_Error {
    guard Int(bitPattern: buf) != 0 else { return Failure.nullPointerArgument }
    let layout = Buffers.rowLayout(width: Int(bitPattern: width), bitsPerPixel: Int(pixelBits))
    buf.pointee.height = height
    buf.pointee.width = width
    buf.pointee.rowBytes = layout.rowBytes
    if flags & Flag.noAllocate != 0 { return layout.alignment }
    buf.pointee.data = Buffers.allocate(height: Int(bitPattern: height), rowBytes: layout.rowBytes, alignment: layout.alignment)
    return buf.pointee.data != nil ? Failure.none : Failure.memoryAllocation
}

@c @implementation
public func vImageCopyBuffer(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>, _ pixelSize: Int,
                             _ flags: vImage_Flags) -> vImage_Error {
    Buffers.copy(plane(src), plane(dest), pixelSize: pixelSize)
}

@c @implementation
public func vImagePermuteChannels_ARGB8888(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                           _ permuteMap: UnsafePointer<UInt8>, _ flags: vImage_Flags) -> vImage_Error {
    Buffers.permute(plane(src), plane(dest), map: permuteMap)
}

@c @implementation
public func vImagePermuteChannels_RGB888(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                         _ permuteMap: UnsafePointer<UInt8>!, _ flags: vImage_Flags) -> vImage_Error {
    Buffers.permute(plane(src), plane(dest), map: permuteMap, channels: 3)
}

@c @implementation
public func vImageConvert_ARGB8888toRGB888(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                           _ flags: vImage_Flags) -> vImage_Error {
    Buffers.dropChannel(plane(src), plane(dest), skip: 0, reversed: false)
}

@c @implementation
public func vImageConvert_RGBA8888toRGB888(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                           _ flags: vImage_Flags) -> vImage_Error {
    Buffers.dropChannel(plane(src), plane(dest), skip: 3, reversed: false)
}

@c @implementation
public func vImageConvert_BGRA8888toRGB888(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                           _ flags: vImage_Flags) -> vImage_Error {
    Buffers.dropChannel(plane(src), plane(dest), skip: 3, reversed: true)
}

@c @implementation
public func vImageConvert_RGB888toARGB8888(_ src: UnsafePointer<vImage_Buffer>,
                                           _ alphaPlane: UnsafePointer<vImage_Buffer>!, _ alpha: Pixel_8,
                                           _ dest: UnsafePointer<vImage_Buffer>, _ premultiply: Bool,
                                           _ flags: vImage_Flags) -> vImage_Error {
    Buffers.addAlpha(plane(src), alphaPlane: plane(alphaPlane), alpha: alpha, plane(dest), position: 0, premultiply: premultiply)
}

@c @implementation
public func vImageConvert_RGB888toRGBA8888(_ src: UnsafePointer<vImage_Buffer>,
                                           _ alphaPlane: UnsafePointer<vImage_Buffer>!, _ alpha: Pixel_8,
                                           _ dest: UnsafePointer<vImage_Buffer>, _ premultiply: Bool,
                                           _ flags: vImage_Flags) -> vImage_Error {
    Buffers.addAlpha(plane(src), alphaPlane: plane(alphaPlane), alpha: alpha, plane(dest), position: 3, premultiply: premultiply)
}

@c @implementation
public func vImageOverwriteChannelsWithScalar_ARGB8888(_ scalar: Pixel_8, _ src: UnsafePointer<vImage_Buffer>,
                                                       _ dest: UnsafePointer<vImage_Buffer>, _ copyMask: UInt8,
                                                       _ flags: vImage_Flags) -> vImage_Error {
    Buffers.overwriteChannels(scalar: scalar, plane(src), plane(dest), mask: copyMask)
}

@c @implementation
public func vImagePremultiplyData_ARGB8888(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                           _ flags: vImage_Flags) -> vImage_Error {
    Buffers.premultiply(plane(src), plane(dest), alpha: 0, forward: true)
}

@c @implementation
public func vImageUnpremultiplyData_ARGB8888(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                             _ flags: vImage_Flags) -> vImage_Error {
    Buffers.premultiply(plane(src), plane(dest), alpha: 0, forward: false)
}

@c @implementation
public func vImagePremultiplyData_RGBA8888(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                           _ flags: vImage_Flags) -> vImage_Error {
    Buffers.premultiply(plane(src), plane(dest), alpha: 3, forward: true)
}

@c @implementation
public func vImageUnpremultiplyData_RGBA8888(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                             _ flags: vImage_Flags) -> vImage_Error {
    Buffers.premultiply(plane(src), plane(dest), alpha: 3, forward: false)
}

@c @implementation
public func vImageHorizontalReflect_ARGB8888(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                             _ flags: vImage_Flags) -> vImage_Error {
    Buffers.move(plane(src), plane(dest), .horizontalReflection)
}

@c @implementation
public func vImageVerticalReflect_ARGB8888(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                           _ flags: vImage_Flags) -> vImage_Error {
    Buffers.move(plane(src), plane(dest), .verticalReflection)
}

@c @implementation
public func vImageRotate90_ARGB8888(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                    _ rotationConstant: UInt8, _ backColor: UnsafePointer<UInt8>,
                                    _ flags: vImage_Flags) -> vImage_Error {
    Buffers.rotate90(plane(src), plane(dest), rotation: rotationConstant)
}

@c @implementation
public func vImageScale_ARGB8888(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                 _ tempBuffer: UnsafeMutableRawPointer!, _ flags: vImage_Flags) -> vImage_Error {
    Buffers.scale(plane(src), plane(dest), channels: 4)
}

@c @implementation
public func vImageScale_Planar8(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                _ tempBuffer: UnsafeMutableRawPointer!, _ flags: vImage_Flags) -> vImage_Error {
    Buffers.scale(plane(src), plane(dest), channels: 1)
}
