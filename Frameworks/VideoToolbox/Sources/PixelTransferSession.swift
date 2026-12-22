import CoreVideo
import Foundation
import VideoToolboxPrivate

/// A session that copies pictures between pixel buffers.
final class PixelTransferSession: ReferenceObject, PropertySession {
    override class var typeID: CFTypeID { 0x56540003 }

    private let lock = NSLock()
    private let transfer = PictureTransfer()
    private var isInvalid = false
    private var values: [String: AnyObject] = [:]

    private static let names: Set<String> = Set([
        kVTPixelTransferPropertyKey_ScalingMode, kVTPixelTransferPropertyKey_DestinationCleanAperture,
        kVTPixelTransferPropertyKey_DestinationPixelAspectRatio, kVTPixelTransferPropertyKey_DownsamplingMode,
        kVTPixelTransferPropertyKey_DestinationColorPrimaries, kVTPixelTransferPropertyKey_DestinationTransferFunction,
        kVTPixelTransferPropertyKey_DestinationICCProfile, kVTPixelTransferPropertyKey_DestinationYCbCrMatrix,
        kVTPixelTransferPropertyKey_RealTime,
    ].map { $0 as String })

    /// Runs a body with the session's state to itself, if the session is still valid.
    private func whileValid<Result>(_ body: () throws(Status) -> Result) throws(Status) -> Result {
        lock.lock()
        defer { lock.unlock() }
        guard !isInvalid else { throw .invalidSession }
        return try body()
    }

    func invalidate() {
        lock.lock()
        defer { lock.unlock() }
        isInvalid = true
        values = [:]
    }

    func supportedProperties() throws(Status) -> [String: PropertyDescription] {
        try whileValid { () throws(Status) in
            var properties = Dictionary(uniqueKeysWithValues: Self.names.map { ($0, PropertyDescription()) })
            // QUIRK: the real-time property can be set and read, and isn't listed. Observed with
            // VTSessionCopySupportedPropertyDictionary on macOS 27.0.1; runPixelTransferTests pins it.
            properties[kVTPixelTransferPropertyKey_RealTime as String] = nil
            func list(_ key: CFString, _ names: [CFString]) { properties[key as String] = .init(.enumeration(names.map { $0 as String })) }
            list(kVTPixelTransferPropertyKey_ScalingMode, [
                kVTScalingMode_Normal, kVTScalingMode_CropSourceToCleanAperture, kVTScalingMode_Letterbox, kVTScalingMode_Trim,
            ])
            list(kVTPixelTransferPropertyKey_DownsamplingMode, [kVTDownsamplingMode_Decimate, kVTDownsamplingMode_Average])
            list(kVTPixelTransferPropertyKey_DestinationYCbCrMatrix, [
                kCVImageBufferYCbCrMatrix_ITU_R_709_2, kCVImageBufferYCbCrMatrix_ITU_R_601_4, kCVImageBufferYCbCrMatrix_ITU_R_2020,
            ])
            list(kVTPixelTransferPropertyKey_DestinationColorPrimaries, [
                kCVImageBufferColorPrimaries_ITU_R_709_2, kCVImageBufferColorPrimaries_P3_D65, kCVImageBufferColorPrimaries_ITU_R_2020,
            ])
            list(kVTPixelTransferPropertyKey_DestinationTransferFunction, [
                kCVImageBufferTransferFunction_ITU_R_709_2, kCVImageBufferTransferFunction_SMPTE_240M_1995,
                kCVImageBufferTransferFunction_ITU_R_2020, kCVImageBufferTransferFunction_SMPTE_ST_428_1, kCVImageBufferTransferFunction_Linear,
            ])
            return properties
        }
    }

    func property(_ key: String) throws(Status) -> AnyObject? {
        try whileValid { () throws(Status) in
            guard Self.names.contains(key) else { throw .propertyNotSupported }
            return values[key]
        }
    }

    func setProperty(_ key: String, to value: AnyObject?) throws(Status) {
        try whileValid { () throws(Status) in
            guard Self.names.contains(key) else { throw .propertyNotSupported }
            // QUIRK: only these are checked, and only for their type: a name nobody knows is kept,
            // and has no effect. Observed with VTSessionSetProperty on macOS 27.0.1;
            // runPixelTransferTests pins it.
            if let value {
                switch key as CFString {
                case kVTPixelTransferPropertyKey_RealTime:
                    guard CFGetTypeID(value) == CFBooleanGetTypeID() else { throw .parameter }
                case kVTPixelTransferPropertyKey_DestinationColorPrimaries, kVTPixelTransferPropertyKey_DestinationTransferFunction:
                    guard value is String else { throw .parameter }
                default: break
                }
            }
            values[key] = value
        }
    }

    func copy(_ source: CVPixelBuffer, to destination: CVPixelBuffer) throws(Status) {
        try whileValid { () throws(Status) in
            // A picture is already in its own buffer.
            guard source !== destination else { return }
            func value(_ key: CFString) -> AnyObject? { values[key as String] }
            let primaries = value(kVTPixelTransferPropertyKey_DestinationColorPrimaries) as? String
            var function = value(kVTPixelTransferPropertyKey_DestinationTransferFunction) as? String
            // QUIRK: BT.2020's curve, which is BT.709's, goes by BT.709's name. Observed with
            // VTPixelTransferSession on macOS 27.0.1; runPixelTransferTests pins it.
            if function == kCVImageBufferTransferFunction_ITU_R_2020 as String { function = kCVImageBufferTransferFunction_ITU_R_709_2 as String }

            var options = TransferOptions()
            options.mode = (value(kVTPixelTransferPropertyKey_ScalingMode) as? String).flatMap(ScalingMode.init) ?? .normal
            options.sourceAperture = CleanAperture(CVBufferCopyAttachment(source, kCVImageBufferCleanApertureKey, nil))
            options.sourceAspect = PixelAspectRatio(CVBufferCopyAttachment(source, kCVImageBufferPixelAspectRatioKey, nil))
            options.destinationAperture = CleanAperture(value(kVTPixelTransferPropertyKey_DestinationCleanAperture))
            options.destinationAspect = PixelAspectRatio(value(kVTPixelTransferPropertyKey_DestinationPixelAspectRatio))
            let matrix = (value(kVTPixelTransferPropertyKey_DestinationYCbCrMatrix) as? String).flatMap(matrixCode)
            options.matrix = matrix

            // QUIRK: colors are converted only from a buffer that names both its primaries and its
            // transfer function, and only if the session names both too. Observed with
            // VTPixelTransferSession on macOS 27.0.1; runPixelTransferTests pins it.
            var color: (primaries: String, function: String)?
            if let primaries, let function, CVBufferCopyAttachment(source, kCVImageBufferColorPrimariesKey, nil) != nil,
               CVBufferCopyAttachment(source, kCVImageBufferTransferFunctionKey, nil) != nil {
                color = (primaries, function)
                options.color = PictureColor(
                    primaries: UInt8(exactly: CVColorPrimariesGetIntegerCodePointForString(primaries as CFString)) ?? 2,
                    transferFunction: UInt8(exactly: CVTransferFunctionGetIntegerCodePointForString(function as CFString)) ?? 2
                )
            }

            try withPicture(source, readOnly: true) { (input) throws(Status) in
                try withPicture(destination, readOnly: false) { (output) throws(Status) in
                    try transfer.transfer(input, into: output, options: options)
                }
            }

            describe(destination, copiedFrom: source, matrix: matrix)
            if options.mode != .normal {
                if let aperture = options.destinationAperture {
                    CVBufferSetAttachment(destination, kCVImageBufferCleanApertureKey, aperture.dictionary, .shouldPropagate)
                } else {
                    CVBufferRemoveAttachment(destination, kCVImageBufferCleanApertureKey)
                }
                let aspect = options.destinationAspect ?? options.sourceAspect
                if options.mode != .crop, let aspect {
                    CVBufferSetAttachment(destination, kCVImageBufferPixelAspectRatioKey, aspect.dictionary, .shouldPropagate)
                } else {
                    CVBufferRemoveAttachment(destination, kCVImageBufferPixelAspectRatioKey)
                }
            }
            if let color, let codes = options.color {
                if codes.primaries == 2 {
                    CVBufferRemoveAttachment(destination, kCVImageBufferColorPrimariesKey)
                } else {
                    CVBufferSetAttachment(destination, kCVImageBufferColorPrimariesKey, color.primaries as CFString, .shouldPropagate)
                }
                if codes.transferFunction != 2 {
                    CVBufferSetAttachment(destination, kCVImageBufferTransferFunctionKey, color.function as CFString, .shouldPropagate)
                }
            }
        }
    }
}

/// The H.273 code of a matrix YUV can be made with.
private func matrixCode(_ name: String) -> UInt8? {
    switch name as CFString {
    case kCVImageBufferYCbCrMatrix_ITU_R_709_2: 1
    case kCVImageBufferYCbCrMatrix_ITU_R_601_4: 6
    case kCVImageBufferYCbCrMatrix_ITU_R_2020: 9
    default: nil
    }
}

/// Gives a buffer what its source says of the picture, once the picture is stretched to it.
private func describe(_ destination: CVPixelBuffer, copiedFrom source: CVPixelBuffer, matrix: UInt8?) {
    CVBufferPropagateAttachments(source, destination)
    let width = CVPixelBufferGetWidth(source), height = CVPixelBufferGetHeight(source)
    let size = (width: CVPixelBufferGetWidth(destination), height: CVPixelBufferGetHeight(destination))
    // QUIRK: a stretched picture's clean aperture is stretched with it, and its pixels' shape is
    // changed so that it looks as it did. Observed with VTPixelTransferSession on macOS 27.0.1;
    // runPixelTransferTests pins it.
    if size != (width, height) {
        if let aperture = CleanAperture(CVBufferCopyAttachment(source, kCVImageBufferCleanApertureKey, nil)) {
            let scaled = aperture.scaled(horizontally: Double(size.width) / Double(width), vertically: Double(size.height) / Double(height))
            CVBufferSetAttachment(destination, kCVImageBufferCleanApertureKey, scaled.dictionary, .shouldPropagate)
        }
        if let aspect = PixelAspectRatio(CVBufferCopyAttachment(source, kCVImageBufferPixelAspectRatioKey, nil)) {
            CVBufferSetAttachment(destination, kCVImageBufferPixelAspectRatioKey,
                                  aspect.stretched(from: (width, height), to: size).dictionary, .shouldPropagate)
        }
    }
    guard let from = PictureFormat(pixelFormatType: CVPixelBufferGetPixelFormatType(source)),
          let to = PictureFormat(pixelFormatType: CVPixelBufferGetPixelFormatType(destination))
    else { return }
    if to.isYUV {
        if let code = matrix ?? (from == .bgra8 ? 1 : nil), let name = CVYCbCrMatrixGetStringForIntegerCodePoint(Int32(code)) {
            CVBufferSetAttachment(destination, kCVImageBufferYCbCrMatrixKey, name.takeUnretainedValue(), .shouldPropagate)
        }
    } else if to == .bgra8, from != .bgra8 {
        CVBufferSetAttachment(destination, kCVImageBufferAlphaChannelIsOpaque, kCFBooleanTrue, .shouldPropagate)
    }
}

extension CleanAperture {
    /// The aperture a dictionary of CoreVideo's describes.
    init?(_ value: AnyObject?) {
        guard let value = value as? NSDictionary else { return nil }
        func number(_ key: CFString) -> Double? { (value[key] as? NSNumber)?.doubleValue }
        guard let width = number(kCVImageBufferCleanApertureWidthKey), let height = number(kCVImageBufferCleanApertureHeightKey) else { return nil }
        self.init(width: width, height: height, horizontalOffset: number(kCVImageBufferCleanApertureHorizontalOffsetKey) ?? 0,
                  verticalOffset: number(kCVImageBufferCleanApertureVerticalOffsetKey) ?? 0)
    }

    var dictionary: NSDictionary {
        [
            kCVImageBufferCleanApertureWidthKey: width, kCVImageBufferCleanApertureHeightKey: height,
            kCVImageBufferCleanApertureHorizontalOffsetKey: horizontalOffset, kCVImageBufferCleanApertureVerticalOffsetKey: verticalOffset,
        ]
    }
}

extension PixelAspectRatio {
    /// The shape a dictionary of CoreVideo's describes.
    init?(_ value: AnyObject?) {
        guard let value = value as? NSDictionary,
              let horizontal = value[kCVImageBufferPixelAspectRatioHorizontalSpacingKey] as? NSNumber,
              let vertical = value[kCVImageBufferPixelAspectRatioVerticalSpacingKey] as? NSNumber
        else { return nil }
        self.init(horizontal: horizontal.intValue, vertical: vertical.intValue)
    }

    var dictionary: NSDictionary {
        [kCVImageBufferPixelAspectRatioHorizontalSpacingKey: horizontal, kCVImageBufferPixelAspectRatioVerticalSpacingKey: vertical]
    }
}

/// The pixel buffer behind a reference; nil for NULL and for another kind of object.
func pixelBuffer(_ reference: UnsafeRawPointer?) -> CVPixelBuffer? {
    guard let value = cfValue(reference), CFGetTypeID(value) == CVPixelBufferGetTypeID() else { return nil }
    return (value as! CVPixelBuffer)
}

/// Makes a session that copies pictures; the caller releases it.
@c(VTPixelTransferSessionCreate)
public func pixelTransferSessionCreate(_ allocator: UnsafeRawPointer?, _ out: UnsafeMutablePointer<UnsafeRawPointer?>?) -> OSStatus {
    status { () throws(Status) in
        guard let out else { throw .parameter }
        out.pointee = retained(PixelTransferSession())
    }
}

/// Ends a session: every later use of it fails.
@c(VTPixelTransferSessionInvalidate)
public func pixelTransferSessionInvalidate(_ session: UnsafeRawPointer?) {
    object(session, as: PixelTransferSession.self)?.invalidate()
}

/// The type identifier of pixel transfer sessions.
@c(VTPixelTransferSessionGetTypeID)
public func pixelTransferSessionGetTypeID() -> CFTypeID {
    PixelTransferSession.typeID
}

/// Copies a picture into another buffer, in that buffer's format and size.
@c(VTPixelTransferSessionTransferImage)
public func pixelTransferSessionTransferImage(
    _ session: UnsafeRawPointer?, _ source: UnsafeRawPointer?, _ destination: UnsafeRawPointer?
) -> OSStatus {
    status { () throws(Status) in
        guard let session = object(session, as: PixelTransferSession.self), let source = pixelBuffer(source),
              let destination = pixelBuffer(destination)
        else { throw .parameter }
        try session.copy(source, to: destination)
    }
}
