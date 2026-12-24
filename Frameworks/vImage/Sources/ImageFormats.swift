import CoreGraphics
import CoreVideo
import vImagePrivate

// These take and give objects of other frameworks, which a function checked against its C declaration can't.

@_cdecl("vImageCVImageFormat_Create")
public func cVImageFormatCreate(_ imageFormatType: UInt32, _ matrix: UnsafePointer<vImage_ARGBToYpCbCrMatrix>!,
                                _ cvImageBufferChromaLocation: CFString!, _ baseColorspace: CGColorSpace!,
                                _ alphaIsOneHint: Int32) -> Unmanaged<vImageCVImageFormat>! {
    reference(makeVideoFormat(imageFormatType, matrix: UnsafeRawPointer(matrix), chromaSiting: cvImageBufferChromaLocation, colorSpace: baseColorspace, alphaIsOne: alphaIsOneHint))
}

@_cdecl("vImageCVImageFormat_CreateWithCVPixelBuffer")
public func cVImageFormatCreateWithCVPixelBuffer(_ buffer: CVPixelBuffer!) -> Unmanaged<vImageCVImageFormat>! {
    reference(makeVideoFormat(of: buffer))
}

@_cdecl("vImageCVImageFormat_GetAlphaHint")
public func cVImageFormatGetAlphaHint(_ format: vImageConstCVImageFormat) -> Int32 {
    videoFormat(optional(format))?.model.alphaHint ?? 0
}

@_cdecl("vImageCVImageFormat_SetAlphaHint")
public func cVImageFormatSetAlphaHint(_ format: vImageCVImageFormat, _ alphaIsOne: Int32) -> vImage_Error {
    guard let format = videoFormat(optional(format)) else { return Failure.nullPointerArgument }
    format.model.setAlphaHint(alphaIsOne)
    return Failure.none
}

@_cdecl("vImageCVImageFormat_GetChannelCount")
public func cVImageFormatGetChannelCount(_ format: vImageConstCVImageFormat) -> UInt32 {
    UInt32(videoFormat(optional(format))?.model.format.names.count ?? 0)
}

@_cdecl("vImageCVImageFormat_GetChannelNames")
public func cVImageFormatGetChannelNames(_ format: vImageConstCVImageFormat) -> UnsafePointer<vImageBufferTypeCode>! {
    (videoFormat(optional(format))?.model.names).map { UnsafePointer($0) }
}

@_cdecl("vImageCVImageFormat_GetChannelDescription")
public func cVImageFormatGetChannelDescription(_ format: vImageConstCVImageFormat,
                                               _ type: vImageBufferTypeCode) -> UnsafePointer<vImageChannelDescription>! {
    videoFormat(optional(format))?.model.range(of: type).map { UnsafeRawPointer($0).assumingMemoryBound(to: vImageChannelDescription.self) }
}

@_cdecl("vImageCVImageFormat_GetChromaSiting")
public func cVImageFormatGetChromaSiting(_ format: vImageConstCVImageFormat) -> Unmanaged<CFString>! {
    videoFormat(optional(format))?.chromaSiting.map { Unmanaged.passUnretained($0) }
}

@_cdecl("vImageCVImageFormat_SetChromaSiting")
public func cVImageFormatSetChromaSiting(_ format: vImageCVImageFormat, _ siting: CFString!) -> vImage_Error {
    guard let format = videoFormat(optional(format)) else { return Failure.nullPointerArgument }
    format.chromaSiting = siting
    return Failure.none
}

@_cdecl("vImageCVImageFormat_GetColorSpace")
public func cVImageFormatGetColorSpace(_ format: vImageConstCVImageFormat) -> Unmanaged<CGColorSpace>! {
    videoFormat(optional(format))?.colorSpace.map { Unmanaged.passUnretained($0) }
}

@_cdecl("vImageCVImageFormat_SetColorSpace")
public func cVImageFormatSetColorSpace(_ format: vImageCVImageFormat, _ colorspace: CGColorSpace!) -> vImage_Error {
    guard let format = videoFormat(optional(format)) else { return Failure.nullPointerArgument }
    format.colorSpace = colorspace
    return Failure.none
}

@_cdecl("vImageCVImageFormat_GetFormatCode")
public func cVImageFormatGetFormatCode(_ format: vImageConstCVImageFormat) -> UInt32 {
    videoFormat(optional(format))?.model.format.code ?? 0
}

@_cdecl("vImageConverter_CreateWithCGImageFormat")
public func converterCreateWithCGImageFormat(_ srcFormat: UnsafePointer<vImage_CGImageFormat>,
                                             _ destFormat: UnsafePointer<vImage_CGImageFormat>,
                                             _ backgroundColor: UnsafePointer<CGFloat>!, _ flags: vImage_Flags,
                                             _ error: UnsafeMutablePointer<vImage_Error>!) -> Unmanaged<vImageConverter>! {
    hand(makeConverter(side(optional(srcFormat)), side(optional(destFormat)), background: backgroundColor), error)
}

@_cdecl("vImageConverter_CreateWithCGColorConversionInfo")
public func converterCreateWithCGColorConversionInfo(_ colorConversionInfoRef: CGColorConversionInfo,
                                                     _ sFormat: UnsafePointer<vImage_CGImageFormat>,
                                                     _ dFormat: UnsafePointer<vImage_CGImageFormat>,
                                                     _ bg: UnsafePointer<CGFloat>!, _ flags: vImage_Flags,
                                                     _ error: UnsafeMutablePointer<vImage_Error>!) -> Unmanaged<vImageConverter>! {
    hand(makeConverter(side(optional(sFormat)), side(optional(dFormat)), background: bg), error)
}

@_cdecl("vImageConverter_CreateForCGToCVImageFormat")
public func converterCreateForCGToCVImageFormat(_ srcFormat: UnsafePointer<vImage_CGImageFormat>,
                                                _ destFormat: vImageCVImageFormat,
                                                _ backgroundColor: UnsafePointer<CGFloat>!, _ flags: vImage_Flags,
                                                _ error: UnsafeMutablePointer<vImage_Error>!) -> Unmanaged<vImageConverter>! {
    guard let source = optional(srcFormat), source.pointee.colorSpace != nil else {
        error?.pointee = optional(srcFormat) != nil ? Failure.invalidImageFormat : Failure.nullPointerArgument
        return nil
    }
    let video = videoFormat(optional(destFormat))
    return hand(makeConverter(side(source), video?.side ?? (ConversionSide(), optional(destFormat) != nil ? Failure.nullPointerArgument : Failure.invalidCVImageFormat), background: backgroundColor), error)
}

@_cdecl("vImageConverter_CreateForCVToCGImageFormat")
public func converterCreateForCVToCGImageFormat(_ srcFormat: vImageCVImageFormat,
                                                _ destFormat: UnsafePointer<vImage_CGImageFormat>,
                                                _ backgroundColor: UnsafePointer<CGFloat>!, _ flags: vImage_Flags,
                                                _ error: UnsafeMutablePointer<vImage_Error>!) -> Unmanaged<vImageConverter>! {
    let video = videoFormat(optional(srcFormat))
    return hand(makeConverter(video?.side ?? (ConversionSide(), optional(srcFormat) != nil ? Failure.nullPointerArgument : Failure.invalidCVImageFormat),
                              side(optional(destFormat)), background: backgroundColor), error)
}

@_cdecl("vImageConverter_GetNumberOfSourceBuffers")
public func converterGetNumberOfSourceBuffers(_ converter: vImageConverter) -> UInt {
    UInt(converterObject(optional(converter))?.converter.source.buffers ?? 0)
}

@_cdecl("vImageConverter_GetNumberOfDestinationBuffers")
public func converterGetNumberOfDestinationBuffers(_ converter: vImageConverter) -> UInt {
    UInt(converterObject(optional(converter))?.converter.destination.buffers ?? 0)
}

@_cdecl("vImageConverter_GetSourceBufferOrder")
public func converterGetSourceBufferOrder(_ converter: vImageConverter) -> UnsafePointer<vImageBufferTypeCode>! {
    (converterObject(optional(converter))?.converter.sourceOrder).map { UnsafePointer($0) }
}

@_cdecl("vImageConverter_GetDestinationBufferOrder")
public func converterGetDestinationBufferOrder(_ converter: vImageConverter) -> UnsafePointer<vImageBufferTypeCode>! {
    (converterObject(optional(converter))?.converter.destinationOrder).map { UnsafePointer($0) }
}

@_cdecl("vImageConverter_MustOperateOutOfPlace")
public func converterMustOperateOutOfPlace(_ converter: vImageConverter, _ srcs: UnsafePointer<vImage_Buffer>!,
                                           _ dests: UnsafePointer<vImage_Buffer>!, _ flags: vImage_Flags) -> vImage_Error {
    guard let converter = converterObject(optional(converter)) else { return Failure.nullPointerArgument }
    return converter.converter.mustOperateOutOfPlace ? Failure.outOfPlaceOperationRequired : Failure.none
}

@_cdecl("vImageConvert_AnyToAny")
public func convertAnyToAny(_ converter: vImageConverter, _ srcs: UnsafePointer<vImage_Buffer>,
                            _ dests: UnsafePointer<vImage_Buffer>, _ tempBuffer: UnsafeMutableRawPointer!,
                            _ flags: vImage_Flags) -> vImage_Error {
    convert(converterObject(optional(converter)), optional(srcs), optional(dests), flags: flags)
}

@_cdecl("vImageCGImageFormat_GetComponentCount")
public func cGImageFormatGetComponentCount(_ format: UnsafePointer<vImage_CGImageFormat>) -> UInt32 {
    guard let format = optional(format)?.pointee else { return 0 }
    let alpha = format.bitmapInfo.rawValue & 0x1f
    return UInt32(colors(format)) + (alpha >= 1 && alpha <= 6 ? 1 : 0)
}

@_cdecl("vImageBuffer_InitWithCGImage")
public func bufferInitWithCGImage(_ buf: UnsafeMutablePointer<vImage_Buffer>,
                                  _ format: UnsafeMutablePointer<vImage_CGImageFormat>,
                                  _ backgroundColor: UnsafePointer<CGFloat>!, _ image: CGImage,
                                  _ flags: vImage_Flags) -> vImage_Error {
    initialize(optional(buf), optional(format), background: backgroundColor, image: optional(image), flags: flags)
}

@_cdecl("vImageCreateCGImageFromBuffer")
public func createCGImageFromBuffer(_ buf: UnsafePointer<vImage_Buffer>, _ format: UnsafePointer<vImage_CGImageFormat>,
                                    _ callback: (@convention(c) (UnsafeMutableRawPointer?, UnsafeMutableRawPointer?) -> Void)!,
                                    _ userData: UnsafeMutableRawPointer!, _ flags: vImage_Flags,
                                    _ error: UnsafeMutablePointer<vImage_Error>!) -> Unmanaged<CGImage>! {
    makeImage(optional(buf), optional(format), callback: callback, userData: userData, flags: flags, error: error)
}

@_cdecl("vImageBuffer_InitForCopyFromCVPixelBuffer")
public func bufferInitForCopyFromCVPixelBuffer(_ buffers: UnsafeMutablePointer<vImage_Buffer>,
                                               _ converter: vImageConverter, _ pixelBuffer: CVPixelBuffer,
                                               _ flags: vImage_Flags) -> vImage_Error {
    initializeForCopy(optional(buffers), converterObject(optional(converter)), source: true, optional(pixelBuffer), flags: flags)
}

@_cdecl("vImageBuffer_InitForCopyToCVPixelBuffer")
public func bufferInitForCopyToCVPixelBuffer(_ buffers: UnsafeMutablePointer<vImage_Buffer>, _ converter: vImageConverter,
                                             _ pixelBuffer: CVPixelBuffer, _ flags: vImage_Flags) -> vImage_Error {
    initializeForCopy(optional(buffers), converterObject(optional(converter)), source: false, optional(pixelBuffer), flags: flags)
}

@_cdecl("vImageBuffer_InitWithCVPixelBuffer")
public func bufferInitWithCVPixelBuffer(_ buffer: UnsafeMutablePointer<vImage_Buffer>,
                                        _ desiredFormat: UnsafeMutablePointer<vImage_CGImageFormat>,
                                        _ cvPixelBuffer: CVPixelBuffer, _ cvImageFormat: vImageCVImageFormat!,
                                        _ backgroundColor: UnsafePointer<CGFloat>!, _ flags: vImage_Flags) -> vImage_Error {
    initialize(optional(buffer), optional(desiredFormat), pixelBuffer: optional(cvPixelBuffer), format: videoFormat(cvImageFormat), background: backgroundColor, flags: flags)
}

@_cdecl("vImageBuffer_CopyToCVPixelBuffer")
public func bufferCopyToCVPixelBuffer(_ buffer: UnsafePointer<vImage_Buffer>,
                                      _ bufferFormat: UnsafePointer<vImage_CGImageFormat>, _ cvPixelBuffer: CVPixelBuffer,
                                      _ cvImageFormat: vImageCVImageFormat!, _ backgroundColor: UnsafePointer<CGFloat>!,
                                      _ flags: vImage_Flags) -> vImage_Error {
    copy(optional(buffer), optional(bufferFormat), to: optional(cvPixelBuffer), format: videoFormat(cvImageFormat), background: backgroundColor, flags: flags)
}
