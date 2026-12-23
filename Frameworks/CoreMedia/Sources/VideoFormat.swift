import CoreMedia
import CoreMediaPrivate
import CoreVideo
import Foundation

/// The attachments of a picture that a description can have as extensions, under the same names.
private let commonKeys: NSArray = [
    kCVImageBufferCleanApertureKey, kCVImageBufferFieldCountKey, kCVImageBufferFieldDetailKey, kCVImageBufferPixelAspectRatioKey,
    kCVImageBufferColorPrimariesKey, kCVImageBufferTransferFunctionKey, kCVImageBufferGammaLevelKey, kCVImageBufferYCbCrMatrixKey,
    kCVImageBufferICCProfileKey, kCVImageBufferChromaLocationTopFieldKey, kCVImageBufferChromaLocationBottomFieldKey,
    kCMFormatDescriptionExtension_MasteringDisplayColorVolume, kCMFormatDescriptionExtension_ContentLightLevelInfo,
    kCMFormatDescriptionExtension_ContentColorVolume, kCMFormatDescriptionExtension_AmbientViewingEnvironment,
    kCMFormatDescriptionExtension_LogTransferFunction,
]

/// What a picture says of itself under the common names.
private func commonAttachments(of buffer: CVImageBuffer) -> NSMutableDictionary {
    let found = NSMutableDictionary()
    for key in commonKeys { if let value = CVBufferCopyAttachment(buffer, key as! CFString, nil) { found[key] = value } }
    return found
}

extension FormatDescriptionObject {
    fileprivate var aperture: PictureAperture {
        func numbers(_ key: CFString, _ names: [CFString]) -> [Double]? {
            guard let dictionary = extensions?[key] as? NSDictionary else { return nil }
            let found = names.compactMap { (dictionary[$0] as? NSNumber)?.doubleValue }
            return found.count == names.count ? found : nil
        }
        let clean = numbers(kCMFormatDescriptionExtension_CleanAperture,
                            [kCMFormatDescriptionKey_CleanApertureWidth, kCMFormatDescriptionKey_CleanApertureHeight,
                             kCMFormatDescriptionKey_CleanApertureHorizontalOffset, kCMFormatDescriptionKey_CleanApertureVerticalOffset])
        let aspect = numbers(kCMFormatDescriptionExtension_PixelAspectRatio,
                             [kCMFormatDescriptionKey_PixelAspectRatioHorizontalSpacing, kCMFormatDescriptionKey_PixelAspectRatioVerticalSpacing])
        return PictureAperture(width: Double(dimensions.width), height: Double(dimensions.height), clean: clean.map { ($0[0], $0[1], $0[2], $0[3]) },
                               pixelAspect: aspect.map { ($0[0], $0[1]) })
    }

    /// Whether pictures in a buffer are of this format.
    func describes(_ buffer: CVImageBuffer) -> Bool {
        guard mediaType == kCMMediaType_Video, CFGetTypeID(buffer) == CVPixelBufferGetTypeID() else { return false }
        let own = NSMutableDictionary()
        for key in commonKeys { if let value = extensions?[key] { own[key] = value } }
        return subType == CVPixelBufferGetPixelFormatType(buffer) && Int(dimensions.width) == CVPixelBufferGetWidth(buffer)
            && Int(dimensions.height) == CVPixelBufferGetHeight(buffer) && own.isEqual(commonAttachments(of: buffer))
    }
}

@_cdecl("CMVideoFormatDescriptionCreate") @implementation
public func CMVideoFormatDescriptionCreate(_ allocator: CFAllocator?, _ codecType: CMVideoCodecType, _ width: Int32, _ height: Int32,
                                           _ extensions: CFDictionary?, _ formatDescriptionOut: UnsafeMutablePointer<CMVideoFormatDescription?>) -> OSStatus {
    createFormat(formatDescriptionOut, kCMMediaType_Video, codecType, extensions) { $0.dimensions = CMVideoDimensions(width: width, height: height) }
}

@_cdecl("CMVideoFormatDescriptionCreateForImageBuffer") @implementation
public func CMVideoFormatDescriptionCreateForImageBuffer(_ allocator: CFAllocator?, _ imageBuffer: CVImageBuffer,
                                                         _ formatDescriptionOut: UnsafeMutablePointer<CMVideoFormatDescription?>) -> OSStatus {
    guard !isMissing(imageBuffer), CFGetTypeID(imageBuffer) == CVPixelBufferGetTypeID() else { return MediaError.badFormat.code }
    let extensions = commonAttachments(of: imageBuffer)
    // QUIRK: these two are there as well. Observed on macOS 27.0; Tests/main.m pins them.
    extensions[kCMFormatDescriptionExtension_BytesPerRow] = CVPixelBufferGetBytesPerRow(imageBuffer)
    extensions[kCMFormatDescriptionExtension_Version] = 2
    return CMVideoFormatDescriptionCreate(allocator, CVPixelBufferGetPixelFormatType(imageBuffer), Int32(CVPixelBufferGetWidth(imageBuffer)),
                                          Int32(CVPixelBufferGetHeight(imageBuffer)), extensions, formatDescriptionOut)
}

@_cdecl("CMVideoFormatDescriptionGetDimensions") @implementation
public func CMVideoFormatDescriptionGetDimensions(_ videoDesc: CMVideoFormatDescription) -> CMVideoDimensions {
    format(videoDesc)?.dimensions ?? CMVideoDimensions(width: 0, height: 0)
}

@_cdecl("CMVideoFormatDescriptionGetPresentationDimensions") @implementation
public func CMVideoFormatDescriptionGetPresentationDimensions(_ videoDesc: CMVideoFormatDescription, _ usePixelAspectRatio: Bool,
                                                              _ useCleanAperture: Bool) -> CGSize {
    guard let size = format(videoDesc)?.aperture.size(usesPixelAspect: usePixelAspectRatio, usesClean: useCleanAperture) else { return .zero }
    return CGSize(width: size.width, height: size.height)
}

@_cdecl("CMVideoFormatDescriptionGetCleanAperture") @implementation
public func CMVideoFormatDescriptionGetCleanAperture(_ videoDesc: CMVideoFormatDescription, _ originIsAtTopLeft: Bool) -> CGRect {
    guard let rect = format(videoDesc)?.aperture.rect(fromTop: originIsAtTopLeft) else { return .zero }
    return CGRect(x: rect.x, y: rect.y, width: rect.width, height: rect.height)
}

@_cdecl("CMVideoFormatDescriptionGetExtensionKeysCommonWithImageBuffers") @implementation
public func CMVideoFormatDescriptionGetExtensionKeysCommonWithImageBuffers() -> Unmanaged<CFArray> { borrowed(commonKeys) }

@_cdecl("CMVideoFormatDescriptionMatchesImageBuffer") @implementation
public func CMVideoFormatDescriptionMatchesImageBuffer(_ desc: CMVideoFormatDescription, _ imageBuffer: CVImageBuffer) -> Bool {
    guard !isMissing(imageBuffer) else { return false }
    return format(desc)?.describes(imageBuffer) ?? false
}

@_cdecl("CMVideoFormatDescriptionCopyTagCollectionArray")
public func copyTagCollections(_ format: AnyObject?, _ out: UnsafeMutablePointer<Unmanaged<CFArray>?>?) -> OSStatus {
    // Only video with several layers has any, and no format made here knows of its layers.
    out?.pointee = nil
    return MediaError.badFormat.code
}

// MARK: - H.264 and HEVC

extension VideoParameterSets.Codec {
    fileprivate var type: CMVideoCodecType { self == .h264 ? kCMVideoCodecType_H264 : kCMVideoCodecType_HEVC }
    fileprivate var atom: String { self == .h264 ? "avcC" : "hvcC" }
}

extension CodedPictureFormat {
    /// What the video tells of its pictures, as the extensions of a description.
    fileprivate var extensions: NSMutableDictionary {
        let result = NSMutableDictionary()
        result[kCMFormatDescriptionExtension_FieldCount] = isInterlaced ? 2 : 1
        result[kCMFormatDescriptionExtension_FullRangeVideo] = isFullRange
        if let pixelAspect {
            result[kCMFormatDescriptionExtension_PixelAspectRatio] = [
                kCMFormatDescriptionKey_PixelAspectRatioHorizontalSpacing: pixelAspect.horizontal,
                kCMFormatDescriptionKey_PixelAspectRatioVerticalSpacing: pixelAspect.vertical,
            ] as NSDictionary
        }
        if chroma == 1 {
            result[kCMFormatDescriptionExtension_ChromaLocationTopField] = Self.name(ofChromaLocation: chromaLocation.top)
            result[kCMFormatDescriptionExtension_ChromaLocationBottomField] = Self.name(ofChromaLocation: chromaLocation.bottom)
        }
        if let colors {
            for (key, name) in [
                (kCMFormatDescriptionExtension_ColorPrimaries, CVColorPrimariesGetStringForIntegerCodePoint(Int32(colors.primaries))),
                (kCMFormatDescriptionExtension_TransferFunction, CVTransferFunctionGetStringForIntegerCodePoint(Int32(colors.transfer))),
                (kCMFormatDescriptionExtension_YCbCrMatrix, CVYCbCrMatrixGetStringForIntegerCodePoint(Int32(colors.matrix))),
            ] { if let name = name?.takeUnretainedValue() { result[key] = name } }
        }
        return result
    }

    private static func name(ofChromaLocation number: Int) -> CFString? {
        switch ChromaLocation(rawValue: number) {
        case .left: kCMFormatDescriptionChromaLocation_Left
        case .center: kCMFormatDescriptionChromaLocation_Center
        case .topLeft: kCMFormatDescriptionChromaLocation_TopLeft
        case .top: kCMFormatDescriptionChromaLocation_Top
        case .bottomLeft: kCMFormatDescriptionChromaLocation_BottomLeft
        case .bottom: kCMFormatDescriptionChromaLocation_Bottom
        case nil: nil
        }
    }
}

private func makeFormat(_ codec: VideoParameterSets.Codec, _ count: Int, _ pointers: UnsafePointer<UnsafePointer<UInt8>>, _ sizes: UnsafePointer<Int>,
                        _ lengthSize: Int32, _ added: NSDictionary?, _ out: UnsafeMutablePointer<CMFormatDescription?>) -> OSStatus {
    var sets: [[UInt8]] = []
    if !isMissing(pointers), !isMissing(sizes), count > 0 {
        sets = (0..<count).map { isMissing(pointers[$0]) ? [] : Array(UnsafeBufferPointer(start: pointers[$0], count: max(sizes[$0], 0))) }
    }
    return create(out, missing: .badFormat) { () throws(MediaError) in
        let sets = try VideoParameterSets(codec: codec, sets: sets, lengthSize: Int(lengthSize)), picture = try sets.format()
        let extensions = picture.extensions, atoms = NSMutableDictionary()
        if codec == .hevc { extensions[kCMFormatDescriptionExtension_BitsPerComponent] = picture.lumaBits }
        if let added { extensions.addEntries(from: added as! [AnyHashable: Any]) }
        atoms.addEntries(from: added?[kCMFormatDescriptionExtension_SampleDescriptionExtensionAtoms] as? [AnyHashable: Any] ?? [:])
        atoms[codec.atom] = Data(try sets.record())
        extensions[kCMFormatDescriptionExtension_SampleDescriptionExtensionAtoms] = atoms
        let format = try FormatDescriptionObject(kCMMediaType_Video, codec.type, extensions)
        format.dimensions = CMVideoDimensions(width: Int32(picture.width), height: Int32(picture.height))
        return format
    }
}

/// Hands out a parameter set, whose bytes are those in the description's own record.
private func getSet(_ codec: VideoParameterSets.Codec, _ reference: AnyObject?, _ index: Int, _ pointerOut: UnsafeMutablePointer<UnsafePointer<UInt8>?>?,
                    _ sizeOut: UnsafeMutablePointer<Int>?, _ countOut: UnsafeMutablePointer<Int>?, _ lengthOut: UnsafeMutablePointer<Int32>?) -> OSStatus {
    let atoms = format(reference)?.extensions?[kCMFormatDescriptionExtension_SampleDescriptionExtensionAtoms] as? NSDictionary
    guard let record = atoms?[codec.atom] as? NSData, let sets = VideoParameterSets(record: Data(referencing: record), codec: codec) else {
        return MediaError.badFormat.code
    }
    countOut?.pointee = sets.sets.count
    lengthOut?.pointee = Int32(sets.lengthSize)
    guard sets.sets.indices.contains(index) else {
        pointerOut?.pointee = nil
        sizeOut?.pointee = 0
        return VideoParameterSets.badArgument.code
    }
    sizeOut?.pointee = sets.sets[index].count
    pointerOut?.pointee = record.bytes.assumingMemoryBound(to: UInt8.self) + sets.offsets[index]
    return noError
}

@_cdecl("CMVideoFormatDescriptionCreateFromH264ParameterSets") @implementation
public func CMVideoFormatDescriptionCreateFromH264ParameterSets(_ allocator: CFAllocator?, _ parameterSetCount: Int,
                                                                _ parameterSetPointers: UnsafePointer<UnsafePointer<UInt8>>,
                                                                _ parameterSetSizes: UnsafePointer<Int>, _ NALUnitHeaderLength: Int32,
                                                                _ formatDescriptionOut: UnsafeMutablePointer<CMFormatDescription?>) -> OSStatus {
    makeFormat(.h264, parameterSetCount, parameterSetPointers, parameterSetSizes, NALUnitHeaderLength, nil, formatDescriptionOut)
}

@_cdecl("CMVideoFormatDescriptionCreateFromHEVCParameterSets") @implementation
public func CMVideoFormatDescriptionCreateFromHEVCParameterSets(_ allocator: CFAllocator?, _ parameterSetCount: Int,
                                                                _ parameterSetPointers: UnsafePointer<UnsafePointer<UInt8>>,
                                                                _ parameterSetSizes: UnsafePointer<Int>, _ NALUnitHeaderLength: Int32,
                                                                _ extensions: CFDictionary?,
                                                                _ formatDescriptionOut: UnsafeMutablePointer<CMFormatDescription?>) -> OSStatus {
    makeFormat(.hevc, parameterSetCount, parameterSetPointers, parameterSetSizes, NALUnitHeaderLength, extensions, formatDescriptionOut)
}

@_cdecl("CMVideoFormatDescriptionGetH264ParameterSetAtIndex") @implementation
public func CMVideoFormatDescriptionGetH264ParameterSetAtIndex(_ videoDesc: CMFormatDescription, _ parameterSetIndex: Int,
                                                               _ parameterSetPointerOut: UnsafeMutablePointer<UnsafePointer<UInt8>?>?,
                                                               _ parameterSetSizeOut: UnsafeMutablePointer<Int>?,
                                                               _ parameterSetCountOut: UnsafeMutablePointer<Int>?,
                                                               _ NALUnitHeaderLengthOut: UnsafeMutablePointer<Int32>?) -> OSStatus {
    getSet(.h264, videoDesc, parameterSetIndex, parameterSetPointerOut, parameterSetSizeOut, parameterSetCountOut, NALUnitHeaderLengthOut)
}

@_cdecl("CMVideoFormatDescriptionGetHEVCParameterSetAtIndex") @implementation
public func CMVideoFormatDescriptionGetHEVCParameterSetAtIndex(_ videoDesc: CMFormatDescription, _ parameterSetIndex: Int,
                                                               _ parameterSetPointerOut: UnsafeMutablePointer<UnsafePointer<UInt8>?>?,
                                                               _ parameterSetSizeOut: UnsafeMutablePointer<Int>?,
                                                               _ parameterSetCountOut: UnsafeMutablePointer<Int>?,
                                                               _ NALUnitHeaderLengthOut: UnsafeMutablePointer<Int32>?) -> OSStatus {
    getSet(.hevc, videoDesc, parameterSetIndex, parameterSetPointerOut, parameterSetSizeOut, parameterSetCountOut, NALUnitHeaderLengthOut)
}
