import vImagePrivate

@c @implementation
public func vImageConvolve_Planar8(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                   _ tempBuffer: UnsafeMutableRawPointer!, _ srcOffsetToROI_X: vImagePixelCount,
                                   _ srcOffsetToROI_Y: vImagePixelCount, _ kernel: UnsafePointer<Int16>!,
                                   _ kernel_height: UInt32, _ kernel_width: UInt32, _ divisor: Int32,
                                   _ backgroundColor: Pixel_8, _ flags: vImage_Flags) -> vImage_Error {
    Convolution.integer(plane(src), plane(dest), x: Int(bitPattern: srcOffsetToROI_X), y: Int(bitPattern: srcOffsetToROI_Y), kernel: kernel, height: Int(kernel_height), width: Int(kernel_width), divisor: divisor, bias: nil,
                        background: Convolution.background(Double(backgroundColor)), channels: 1, flags: flags)
}

@c @implementation
public func vImageConvolveWithBias_Planar8(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                           _ tempBuffer: UnsafeMutableRawPointer!, _ srcOffsetToROI_X: vImagePixelCount,
                                           _ srcOffsetToROI_Y: vImagePixelCount, _ kernel: UnsafePointer<Int16>!,
                                           _ kernel_height: UInt32, _ kernel_width: UInt32, _ divisor: Int32,
                                           _ bias: Int32, _ backgroundColor: Pixel_8,
                                           _ flags: vImage_Flags) -> vImage_Error {
    Convolution.integer(plane(src), plane(dest), x: Int(bitPattern: srcOffsetToROI_X), y: Int(bitPattern: srcOffsetToROI_Y), kernel: kernel, height: Int(kernel_height), width: Int(kernel_width), divisor: divisor, bias: bias,
                        background: Convolution.background(Double(backgroundColor)), channels: 1, flags: flags)
}

@c @implementation
public func vImageConvolve_ARGB8888(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                    _ tempBuffer: UnsafeMutableRawPointer!, _ srcOffsetToROI_X: vImagePixelCount,
                                    _ srcOffsetToROI_Y: vImagePixelCount, _ kernel: UnsafePointer<Int16>!,
                                    _ kernel_height: UInt32, _ kernel_width: UInt32, _ divisor: Int32,
                                    _ backgroundColor: UnsafePointer<UInt8>!, _ flags: vImage_Flags) -> vImage_Error {
    Convolution.integer(plane(src), plane(dest), x: Int(bitPattern: srcOffsetToROI_X), y: Int(bitPattern: srcOffsetToROI_Y), kernel: kernel, height: Int(kernel_height), width: Int(kernel_width), divisor: divisor, bias: nil,
                        background: Convolution.background(bytes: backgroundColor, channels: 4), channels: 4, flags: flags)
}

@c @implementation
public func vImageConvolveWithBias_ARGB8888(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                            _ tempBuffer: UnsafeMutableRawPointer!, _ srcOffsetToROI_X: vImagePixelCount,
                                            _ srcOffsetToROI_Y: vImagePixelCount, _ kernel: UnsafePointer<Int16>!,
                                            _ kernel_height: UInt32, _ kernel_width: UInt32, _ divisor: Int32,
                                            _ bias: Int32, _ backgroundColor: UnsafePointer<UInt8>!,
                                            _ flags: vImage_Flags) -> vImage_Error {
    Convolution.integer(plane(src), plane(dest), x: Int(bitPattern: srcOffsetToROI_X), y: Int(bitPattern: srcOffsetToROI_Y), kernel: kernel, height: Int(kernel_height), width: Int(kernel_width), divisor: divisor, bias: bias,
                        background: Convolution.background(bytes: backgroundColor, channels: 4), channels: 4, flags: flags)
}

@c @implementation
public func vImageConvolveMultiKernel_ARGB8888(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                               _ tempBuffer: UnsafeMutableRawPointer!,
                                               _ srcOffsetToROI_X: vImagePixelCount, _ srcOffsetToROI_Y: vImagePixelCount,
                                               _ kernels: UnsafeMutablePointer<UnsafePointer<Int16>?>!,
                                               _ kernel_height: UInt32, _ kernel_width: UInt32,
                                               _ divisors: UnsafePointer<Int32>!, _ biases: UnsafePointer<Int32>!,
                                               _ backgroundColor: UnsafePointer<UInt8>!,
                                               _ flags: vImage_Flags) -> vImage_Error {
    guard let kernels, let divisors, let biases else { return Failure.nullPointerArgument }
    return Convolution.integer(plane(src), plane(dest), x: Int(bitPattern: srcOffsetToROI_X), y: Int(bitPattern: srcOffsetToROI_Y), kernels: (0..<4).map { kernels[$0] }, height: Int(kernel_height),
                               width: Int(kernel_width), divisors: (0..<4).map { divisors[$0] }, biases: (0..<4).map { biases[$0] },
                               background: Convolution.background(bytes: backgroundColor, channels: 4), channels: 4, flags: flags)
}

@c @implementation
public func vImageConvolveFloatKernel_ARGB8888(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                               _ tempBuffer: UnsafeMutableRawPointer!,
                                               _ srcOffsetToROI_X: vImagePixelCount, _ srcOffsetToROI_Y: vImagePixelCount,
                                               _ kernel: UnsafePointer<Float>!, _ kernelHeight: UInt32,
                                               _ kernelWidth: UInt32, _ bias: Float,
                                               _ backgroundColor: UnsafePointer<UInt8>!,
                                               _ flags: vImage_Flags) -> vImage_Error {
    // This one filters alpha always.
    if flags & Flag.leaveAlphaUnchanged != 0 { return Failure.unknownFlagsBit }
    return Convolution.float(plane(src), plane(dest), x: Int(bitPattern: srcOffsetToROI_X), y: Int(bitPattern: srcOffsetToROI_Y), kernel: kernel, height: Int(kernelHeight), width: Int(kernelWidth), bias: bias, .byte, channels: 4,
                             background: Convolution.background(bytes: backgroundColor, channels: 4), flags: flags)
}

@c @implementation
public func vImageConvolve_PlanarF(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                   _ tempBuffer: UnsafeMutableRawPointer!, _ srcOffsetToROI_X: vImagePixelCount,
                                   _ srcOffsetToROI_Y: vImagePixelCount, _ kernel: UnsafePointer<Float>!,
                                   _ kernel_height: UInt32, _ kernel_width: UInt32, _ backgroundColor: Pixel_F,
                                   _ flags: vImage_Flags) -> vImage_Error {
    Convolution.float(plane(src), plane(dest), x: Int(bitPattern: srcOffsetToROI_X), y: Int(bitPattern: srcOffsetToROI_Y), kernel: kernel, height: Int(kernel_height), width: Int(kernel_width), bias: 0, .float, channels: 1,
                      background: Convolution.background(Double(backgroundColor)), flags: flags)
}

@c @implementation
public func vImageConvolveWithBias_PlanarF(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                           _ tempBuffer: UnsafeMutableRawPointer!, _ srcOffsetToROI_X: vImagePixelCount,
                                           _ srcOffsetToROI_Y: vImagePixelCount, _ kernel: UnsafePointer<Float>!,
                                           _ kernel_height: UInt32, _ kernel_width: UInt32, _ bias: Float,
                                           _ backgroundColor: Pixel_F, _ flags: vImage_Flags) -> vImage_Error {
    Convolution.float(plane(src), plane(dest), x: Int(bitPattern: srcOffsetToROI_X), y: Int(bitPattern: srcOffsetToROI_Y), kernel: kernel, height: Int(kernel_height), width: Int(kernel_width), bias: bias, .float, channels: 1,
                      background: Convolution.background(Double(backgroundColor)), flags: flags)
}

@c @implementation
public func vImageConvolve_ARGBFFFF(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                    _ tempBuffer: UnsafeMutableRawPointer!, _ srcOffsetToROI_X: vImagePixelCount,
                                    _ srcOffsetToROI_Y: vImagePixelCount, _ kernel: UnsafePointer<Float>!,
                                    _ kernel_height: UInt32, _ kernel_width: UInt32,
                                    _ backgroundColor: UnsafePointer<Float>!, _ flags: vImage_Flags) -> vImage_Error {
    Convolution.float(plane(src), plane(dest), x: Int(bitPattern: srcOffsetToROI_X), y: Int(bitPattern: srcOffsetToROI_Y), kernel: kernel, height: Int(kernel_height), width: Int(kernel_width), bias: 0, .float, channels: 4,
                      background: Convolution.background(floats: backgroundColor, channels: 4), flags: flags)
}

@c @implementation
public func vImageConvolveWithBias_ARGBFFFF(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                            _ tempBuffer: UnsafeMutableRawPointer!, _ srcOffsetToROI_X: vImagePixelCount,
                                            _ srcOffsetToROI_Y: vImagePixelCount, _ kernel: UnsafePointer<Float>!,
                                            _ kernel_height: UInt32, _ kernel_width: UInt32, _ bias: Float,
                                            _ backgroundColor: UnsafePointer<Float>!,
                                            _ flags: vImage_Flags) -> vImage_Error {
    Convolution.float(plane(src), plane(dest), x: Int(bitPattern: srcOffsetToROI_X), y: Int(bitPattern: srcOffsetToROI_Y), kernel: kernel, height: Int(kernel_height), width: Int(kernel_width), bias: bias, .float, channels: 4,
                      background: Convolution.background(floats: backgroundColor, channels: 4), flags: flags)
}

@c @implementation
public func vImageConvolve_Planar16F(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                     _ tempBuffer: UnsafeMutableRawPointer!, _ srcOffsetToROI_X: vImagePixelCount,
                                     _ srcOffsetToROI_Y: vImagePixelCount, _ kernel: UnsafePointer<Float>!,
                                     _ kernel_height: UInt32, _ kernel_width: UInt32, _ backgroundColor: Pixel_16F,
                                     _ flags: vImage_Flags) -> vImage_Error {
    Convolution.float(plane(src), plane(dest), x: Int(bitPattern: srcOffsetToROI_X), y: Int(bitPattern: srcOffsetToROI_Y), kernel: kernel, height: Int(kernel_height), width: Int(kernel_width), bias: 0, .half, channels: 1,
                      background: Convolution.background(half: backgroundColor), flags: flags)
}

@c @implementation
public func vImageConvolveWithBias_Planar16F(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                             _ tempBuffer: UnsafeMutableRawPointer!, _ srcOffsetToROI_X: vImagePixelCount,
                                             _ srcOffsetToROI_Y: vImagePixelCount, _ kernel: UnsafePointer<Float>!,
                                             _ kernel_height: UInt32, _ kernel_width: UInt32, _ bias: Float,
                                             _ backgroundColor: Pixel_16F, _ flags: vImage_Flags) -> vImage_Error {
    Convolution.float(plane(src), plane(dest), x: Int(bitPattern: srcOffsetToROI_X), y: Int(bitPattern: srcOffsetToROI_Y), kernel: kernel, height: Int(kernel_height), width: Int(kernel_width), bias: bias, .half, channels: 1,
                      background: Convolution.background(half: backgroundColor), flags: flags)
}

@c @implementation
public func vImageConvolve_ARGB16F(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                   _ tempBuffer: UnsafeMutableRawPointer!, _ srcOffsetToROI_X: vImagePixelCount,
                                   _ srcOffsetToROI_Y: vImagePixelCount, _ kernel: UnsafePointer<Float>!,
                                   _ kernel_height: UInt32, _ kernel_width: UInt32,
                                   _ backgroundColor: UnsafePointer<UInt16>!, _ flags: vImage_Flags) -> vImage_Error {
    Convolution.float(plane(src), plane(dest), x: Int(bitPattern: srcOffsetToROI_X), y: Int(bitPattern: srcOffsetToROI_Y), kernel: kernel, height: Int(kernel_height), width: Int(kernel_width), bias: 0, .half, channels: 4,
                      background: Convolution.background(halves: backgroundColor, channels: 4), flags: flags)
}

@c @implementation
public func vImageConvolveWithBias_ARGB16F(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                           _ tempBuffer: UnsafeMutableRawPointer!, _ srcOffsetToROI_X: vImagePixelCount,
                                           _ srcOffsetToROI_Y: vImagePixelCount, _ kernel: UnsafePointer<Float>!,
                                           _ kernel_height: UInt32, _ kernel_width: UInt32, _ bias: Float,
                                           _ backgroundColor: UnsafePointer<UInt16>!,
                                           _ flags: vImage_Flags) -> vImage_Error {
    Convolution.float(plane(src), plane(dest), x: Int(bitPattern: srcOffsetToROI_X), y: Int(bitPattern: srcOffsetToROI_Y), kernel: kernel, height: Int(kernel_height), width: Int(kernel_width), bias: bias, .half, channels: 4,
                      background: Convolution.background(halves: backgroundColor, channels: 4), flags: flags)
}

@c @implementation
public func vImageSepConvolve_Planar8(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                      _ tempBuffer: UnsafeMutableRawPointer!, _ srcOffsetToROI_X: vImagePixelCount,
                                      _ srcOffsetToROI_Y: vImagePixelCount, _ kernelX: UnsafePointer<Float>!,
                                      _ kernelX_width: UInt32, _ kernelY: UnsafePointer<Float>!, _ kernelY_width: UInt32,
                                      _ bias: Float, _ backgroundColor: Pixel_16U, _ flags: vImage_Flags) -> vImage_Error {
    Convolution.separable(plane(src), plane(dest), x: Int(bitPattern: srcOffsetToROI_X), y: Int(bitPattern: srcOffsetToROI_Y), across: kernelX, width: Int(kernelX_width), down: kernelY, height: Int(kernelY_width), bias: bias, .byte,
                          channels: 1, background: Convolution.background(Double(backgroundColor)), flags: flags)
}

@c @implementation
public func vImageSepConvolve_ARGB8888(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                       _ tempBuffer: UnsafeMutableRawPointer!, _ srcOffsetToROI_X: vImagePixelCount,
                                       _ srcOffsetToROI_Y: vImagePixelCount, _ kernelX: UnsafePointer<Float>!,
                                       _ kernelX_width: UInt32, _ kernelY: UnsafePointer<Float>!, _ kernelY_width: UInt32,
                                       _ bias: Float, _ backgroundColor: UnsafePointer<UInt8>!,
                                       _ flags: vImage_Flags) -> vImage_Error {
    // A kernel with weights left out is refused here, and alpha is filtered whatever the flags say.
    if flags & Flag.truncateKernel != 0 { return Failure.unknownFlagsBit }
    return Convolution.separable(plane(src), plane(dest), x: Int(bitPattern: srcOffsetToROI_X), y: Int(bitPattern: srcOffsetToROI_Y), across: kernelX, width: Int(kernelX_width), down: kernelY, height: Int(kernelY_width), bias: bias, .byte,
                                 channels: 4, background: Convolution.background(bytes: backgroundColor, channels: 4),
                                 flags: flags & ~Flag.leaveAlphaUnchanged)
}

@c @implementation
public func vImageSepConvolve_PlanarF(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                      _ tempBuffer: UnsafeMutableRawPointer!, _ srcOffsetToROI_X: vImagePixelCount,
                                      _ srcOffsetToROI_Y: vImagePixelCount, _ kernelX: UnsafePointer<Float>!,
                                      _ kernelX_width: UInt32, _ kernelY: UnsafePointer<Float>!, _ kernelY_width: UInt32,
                                      _ bias: Float, _ backgroundColor: Pixel_F, _ flags: vImage_Flags) -> vImage_Error {
    Convolution.separable(plane(src), plane(dest), x: Int(bitPattern: srcOffsetToROI_X), y: Int(bitPattern: srcOffsetToROI_Y), across: kernelX, width: Int(kernelX_width), down: kernelY, height: Int(kernelY_width), bias: bias, .float,
                          channels: 1, background: Convolution.background(Double(backgroundColor)), flags: flags)
}

@c @implementation
public func vImageSepConvolve_Planar16F(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                        _ tempBuffer: UnsafeMutableRawPointer!, _ srcOffsetToROI_X: vImagePixelCount,
                                        _ srcOffsetToROI_Y: vImagePixelCount, _ kernelX: UnsafePointer<Float>!,
                                        _ kernelX_width: UInt32, _ kernelY: UnsafePointer<Float>!, _ kernelY_width: UInt32,
                                        _ bias: Float, _ backgroundColor: Pixel_16F,
                                        _ flags: vImage_Flags) -> vImage_Error {
    Convolution.separable(plane(src), plane(dest), x: Int(bitPattern: srcOffsetToROI_X), y: Int(bitPattern: srcOffsetToROI_Y), across: kernelX, width: Int(kernelX_width), down: kernelY, height: Int(kernelY_width), bias: bias, .half,
                          channels: 1, background: Convolution.background(half: backgroundColor), flags: flags)
}

@c @implementation
public func vImageBoxConvolve_Planar8(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                      _ tempBuffer: UnsafeMutableRawPointer!, _ srcOffsetToROI_X: vImagePixelCount,
                                      _ srcOffsetToROI_Y: vImagePixelCount, _ kernel_height: UInt32,
                                      _ kernel_width: UInt32, _ backgroundColor: Pixel_8,
                                      _ flags: vImage_Flags) -> vImage_Error {
    Convolution.blur(plane(src), plane(dest), x: Int(bitPattern: srcOffsetToROI_X), y: Int(bitPattern: srcOffsetToROI_Y), height: Int(kernel_height), width: Int(kernel_width),
                     background: Convolution.background(Double(backgroundColor)), channels: 1, tent: false, flags: flags)
}

@c @implementation
public func vImageBoxConvolve_ARGB8888(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                       _ tempBuffer: UnsafeMutableRawPointer!, _ srcOffsetToROI_X: vImagePixelCount,
                                       _ srcOffsetToROI_Y: vImagePixelCount, _ kernel_height: UInt32,
                                       _ kernel_width: UInt32, _ backgroundColor: UnsafePointer<UInt8>!,
                                       _ flags: vImage_Flags) -> vImage_Error {
    Convolution.blur(plane(src), plane(dest), x: Int(bitPattern: srcOffsetToROI_X), y: Int(bitPattern: srcOffsetToROI_Y), height: Int(kernel_height), width: Int(kernel_width),
                     background: Convolution.background(bytes: backgroundColor, channels: 4), channels: 4, tent: false, flags: flags)
}

@c @implementation
public func vImageTentConvolve_Planar8(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                       _ tempBuffer: UnsafeMutableRawPointer!, _ srcOffsetToROI_X: vImagePixelCount,
                                       _ srcOffsetToROI_Y: vImagePixelCount, _ kernel_height: UInt32,
                                       _ kernel_width: UInt32, _ backgroundColor: Pixel_8,
                                       _ flags: vImage_Flags) -> vImage_Error {
    Convolution.blur(plane(src), plane(dest), x: Int(bitPattern: srcOffsetToROI_X), y: Int(bitPattern: srcOffsetToROI_Y), height: Int(kernel_height), width: Int(kernel_width),
                     background: Convolution.background(Double(backgroundColor)), channels: 1, tent: true, flags: flags)
}

@c @implementation
public func vImageTentConvolve_ARGB8888(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                        _ tempBuffer: UnsafeMutableRawPointer!, _ srcOffsetToROI_X: vImagePixelCount,
                                        _ srcOffsetToROI_Y: vImagePixelCount, _ kernel_height: UInt32,
                                        _ kernel_width: UInt32, _ backgroundColor: UnsafePointer<UInt8>!,
                                        _ flags: vImage_Flags) -> vImage_Error {
    Convolution.blur(plane(src), plane(dest), x: Int(bitPattern: srcOffsetToROI_X), y: Int(bitPattern: srcOffsetToROI_Y), height: Int(kernel_height), width: Int(kernel_width),
                     background: Convolution.background(bytes: backgroundColor, channels: 4), channels: 4, tent: true, flags: flags)
}
