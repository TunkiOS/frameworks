import vImagePrivate

@c @implementation
public func vImageDilate_Planar8(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                 _ srcOffsetToROI_X: vImagePixelCount, _ srcOffsetToROI_Y: vImagePixelCount,
                                 _ kernel: UnsafePointer<UInt8>, _ kernel_height: vImagePixelCount,
                                 _ kernel_width: vImagePixelCount, _ flags: vImage_Flags) -> vImage_Error {
    Morphology.shape8(plane(src), plane(dest), x: Int(bitPattern: srcOffsetToROI_X), y: Int(bitPattern: srcOffsetToROI_Y), kernel: optional(kernel), height: Int(bitPattern: kernel_height),
                       width: Int(bitPattern: kernel_width), flags: flags, channels: 1, largest: true)
}

@c @implementation
public func vImageDilate_ARGB8888(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                  _ srcOffsetToROI_X: vImagePixelCount, _ srcOffsetToROI_Y: vImagePixelCount,
                                  _ kernel: UnsafePointer<UInt8>, _ kernel_height: vImagePixelCount,
                                  _ kernel_width: vImagePixelCount, _ flags: vImage_Flags) -> vImage_Error {
    Morphology.shape8(plane(src), plane(dest), x: Int(bitPattern: srcOffsetToROI_X), y: Int(bitPattern: srcOffsetToROI_Y), kernel: optional(kernel), height: Int(bitPattern: kernel_height),
                       width: Int(bitPattern: kernel_width), flags: flags, channels: 4, largest: true)
}

@c @implementation
public func vImageDilate_PlanarF(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                 _ srcOffsetToROI_X: vImagePixelCount, _ srcOffsetToROI_Y: vImagePixelCount,
                                 _ kernel: UnsafePointer<Float>, _ kernel_height: vImagePixelCount,
                                 _ kernel_width: vImagePixelCount, _ flags: vImage_Flags) -> vImage_Error {
    Morphology.shapeF(plane(src), plane(dest), x: Int(bitPattern: srcOffsetToROI_X), y: Int(bitPattern: srcOffsetToROI_Y), kernel: optional(kernel), height: Int(bitPattern: kernel_height),
                       width: Int(bitPattern: kernel_width), flags: flags, channels: 1, largest: true)
}

@c @implementation
public func vImageDilate_ARGBFFFF(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                  _ srcOffsetToROI_X: vImagePixelCount, _ srcOffsetToROI_Y: vImagePixelCount,
                                  _ kernel: UnsafePointer<Float>, _ kernel_height: vImagePixelCount,
                                  _ kernel_width: vImagePixelCount, _ flags: vImage_Flags) -> vImage_Error {
    Morphology.shapeF(plane(src), plane(dest), x: Int(bitPattern: srcOffsetToROI_X), y: Int(bitPattern: srcOffsetToROI_Y), kernel: optional(kernel), height: Int(bitPattern: kernel_height),
                       width: Int(bitPattern: kernel_width), flags: flags, channels: 4, largest: true)
}

@c @implementation
public func vImageErode_Planar8(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                _ srcOffsetToROI_X: vImagePixelCount, _ srcOffsetToROI_Y: vImagePixelCount,
                                _ kernel: UnsafePointer<UInt8>, _ kernel_height: vImagePixelCount,
                                _ kernel_width: vImagePixelCount, _ flags: vImage_Flags) -> vImage_Error {
    Morphology.shape8(plane(src), plane(dest), x: Int(bitPattern: srcOffsetToROI_X), y: Int(bitPattern: srcOffsetToROI_Y), kernel: optional(kernel), height: Int(bitPattern: kernel_height),
                       width: Int(bitPattern: kernel_width), flags: flags, channels: 1, largest: false)
}

@c @implementation
public func vImageErode_ARGB8888(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                 _ srcOffsetToROI_X: vImagePixelCount, _ srcOffsetToROI_Y: vImagePixelCount,
                                 _ kernel: UnsafePointer<UInt8>, _ kernel_height: vImagePixelCount,
                                 _ kernel_width: vImagePixelCount, _ flags: vImage_Flags) -> vImage_Error {
    Morphology.shape8(plane(src), plane(dest), x: Int(bitPattern: srcOffsetToROI_X), y: Int(bitPattern: srcOffsetToROI_Y), kernel: optional(kernel), height: Int(bitPattern: kernel_height),
                       width: Int(bitPattern: kernel_width), flags: flags, channels: 4, largest: false)
}

@c @implementation
public func vImageErode_PlanarF(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                _ srcOffsetToROI_X: vImagePixelCount, _ srcOffsetToROI_Y: vImagePixelCount,
                                _ kernel: UnsafePointer<Float>, _ kernel_height: vImagePixelCount,
                                _ kernel_width: vImagePixelCount, _ flags: vImage_Flags) -> vImage_Error {
    Morphology.shapeF(plane(src), plane(dest), x: Int(bitPattern: srcOffsetToROI_X), y: Int(bitPattern: srcOffsetToROI_Y), kernel: optional(kernel), height: Int(bitPattern: kernel_height),
                       width: Int(bitPattern: kernel_width), flags: flags, channels: 1, largest: false)
}

@c @implementation
public func vImageErode_ARGBFFFF(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                 _ srcOffsetToROI_X: vImagePixelCount, _ srcOffsetToROI_Y: vImagePixelCount,
                                 _ kernel: UnsafePointer<Float>, _ kernel_height: vImagePixelCount,
                                 _ kernel_width: vImagePixelCount, _ flags: vImage_Flags) -> vImage_Error {
    Morphology.shapeF(plane(src), plane(dest), x: Int(bitPattern: srcOffsetToROI_X), y: Int(bitPattern: srcOffsetToROI_Y), kernel: optional(kernel), height: Int(bitPattern: kernel_height),
                       width: Int(bitPattern: kernel_width), flags: flags, channels: 4, largest: false)
}

@c @implementation
public func vImageMax_Planar8(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                              _ tempBuffer: UnsafeMutableRawPointer!, _ srcOffsetToROI_X: vImagePixelCount,
                              _ srcOffsetToROI_Y: vImagePixelCount, _ kernel_height: vImagePixelCount,
                              _ kernel_width: vImagePixelCount, _ flags: vImage_Flags) -> vImage_Error {
    Morphology.extreme8(plane(src), plane(dest), x: Int(bitPattern: srcOffsetToROI_X), y: Int(bitPattern: srcOffsetToROI_Y), height: Int(bitPattern: kernel_height),
                         width: Int(bitPattern: kernel_width), flags: flags, channels: 1, largest: true)
}

@c @implementation
public func vImageMax_ARGB8888(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                               _ tempBuffer: UnsafeMutableRawPointer!, _ srcOffsetToROI_X: vImagePixelCount,
                               _ srcOffsetToROI_Y: vImagePixelCount, _ kernel_height: vImagePixelCount,
                               _ kernel_width: vImagePixelCount, _ flags: vImage_Flags) -> vImage_Error {
    Morphology.extreme8(plane(src), plane(dest), x: Int(bitPattern: srcOffsetToROI_X), y: Int(bitPattern: srcOffsetToROI_Y), height: Int(bitPattern: kernel_height),
                         width: Int(bitPattern: kernel_width), flags: flags, channels: 4, largest: true)
}

@c @implementation
public func vImageMax_PlanarF(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                              _ tempBuffer: UnsafeMutableRawPointer!, _ srcOffsetToROI_X: vImagePixelCount,
                              _ srcOffsetToROI_Y: vImagePixelCount, _ kernel_height: vImagePixelCount,
                              _ kernel_width: vImagePixelCount, _ flags: vImage_Flags) -> vImage_Error {
    Morphology.extremeF(plane(src), plane(dest), x: Int(bitPattern: srcOffsetToROI_X), y: Int(bitPattern: srcOffsetToROI_Y), height: Int(bitPattern: kernel_height),
                         width: Int(bitPattern: kernel_width), flags: flags, channels: 1, largest: true)
}

@c @implementation
public func vImageMax_ARGBFFFF(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                               _ tempBuffer: UnsafeMutableRawPointer!, _ srcOffsetToROI_X: vImagePixelCount,
                               _ srcOffsetToROI_Y: vImagePixelCount, _ kernel_height: vImagePixelCount,
                               _ kernel_width: vImagePixelCount, _ flags: vImage_Flags) -> vImage_Error {
    Morphology.extremeF(plane(src), plane(dest), x: Int(bitPattern: srcOffsetToROI_X), y: Int(bitPattern: srcOffsetToROI_Y), height: Int(bitPattern: kernel_height),
                         width: Int(bitPattern: kernel_width), flags: flags, channels: 4, largest: true)
}

@c @implementation
public func vImageMin_Planar8(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                              _ tempBuffer: UnsafeMutableRawPointer!, _ srcOffsetToROI_X: vImagePixelCount,
                              _ srcOffsetToROI_Y: vImagePixelCount, _ kernel_height: vImagePixelCount,
                              _ kernel_width: vImagePixelCount, _ flags: vImage_Flags) -> vImage_Error {
    Morphology.extreme8(plane(src), plane(dest), x: Int(bitPattern: srcOffsetToROI_X), y: Int(bitPattern: srcOffsetToROI_Y), height: Int(bitPattern: kernel_height),
                         width: Int(bitPattern: kernel_width), flags: flags, channels: 1, largest: false)
}

@c @implementation
public func vImageMin_ARGB8888(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                               _ tempBuffer: UnsafeMutableRawPointer!, _ srcOffsetToROI_X: vImagePixelCount,
                               _ srcOffsetToROI_Y: vImagePixelCount, _ kernel_height: vImagePixelCount,
                               _ kernel_width: vImagePixelCount, _ flags: vImage_Flags) -> vImage_Error {
    Morphology.extreme8(plane(src), plane(dest), x: Int(bitPattern: srcOffsetToROI_X), y: Int(bitPattern: srcOffsetToROI_Y), height: Int(bitPattern: kernel_height),
                         width: Int(bitPattern: kernel_width), flags: flags, channels: 4, largest: false)
}

@c @implementation
public func vImageMin_PlanarF(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                              _ tempBuffer: UnsafeMutableRawPointer!, _ srcOffsetToROI_X: vImagePixelCount,
                              _ srcOffsetToROI_Y: vImagePixelCount, _ kernel_height: vImagePixelCount,
                              _ kernel_width: vImagePixelCount, _ flags: vImage_Flags) -> vImage_Error {
    Morphology.extremeF(plane(src), plane(dest), x: Int(bitPattern: srcOffsetToROI_X), y: Int(bitPattern: srcOffsetToROI_Y), height: Int(bitPattern: kernel_height),
                         width: Int(bitPattern: kernel_width), flags: flags, channels: 1, largest: false)
}

@c @implementation
public func vImageMin_ARGBFFFF(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                               _ tempBuffer: UnsafeMutableRawPointer!, _ srcOffsetToROI_X: vImagePixelCount,
                               _ srcOffsetToROI_Y: vImagePixelCount, _ kernel_height: vImagePixelCount,
                               _ kernel_width: vImagePixelCount, _ flags: vImage_Flags) -> vImage_Error {
    Morphology.extremeF(plane(src), plane(dest), x: Int(bitPattern: srcOffsetToROI_X), y: Int(bitPattern: srcOffsetToROI_Y), height: Int(bitPattern: kernel_height),
                         width: Int(bitPattern: kernel_width), flags: flags, channels: 4, largest: false)
}
