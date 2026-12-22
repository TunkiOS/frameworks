import CoreMedia
import CoreVideo
import Foundation
import VideoToolbox

private func buffer(_ format: OSType = kCVPixelFormatType_32BGRA, _ width: Int, _ height: Int) -> CVPixelBuffer {
    var made: CVPixelBuffer?
    let attributes = [kCVPixelBufferIOSurfacePropertiesKey: [:] as NSDictionary] as NSDictionary
    precondition(CVPixelBufferCreate(nil, width, height, format, attributes, &made) == kCVReturnSuccess)
    return made!
}

private func picture(_ width: Int, _ height: Int, _ color: (Int, Int) -> [UInt8]) -> CVPixelBuffer {
    let made = buffer(kCVPixelFormatType_32BGRA, width, height)
    CVPixelBufferLockBaseAddress(made, [])
    defer { CVPixelBufferUnlockBaseAddress(made, []) }
    let base = CVPixelBufferGetBaseAddress(made)!, stride = CVPixelBufferGetBytesPerRow(made)
    for y in 0..<height {
        for x in 0..<width {
            for (channel, value) in (color(x, y) + [255]).enumerated() { base.storeBytes(of: value, toByteOffset: y * stride + x * 4 + channel, as: UInt8.self) }
        }
    }
    return made
}

/// Blue says how far across a pixel is, green how far down, and red that it is in the picture.
private func gradient(_ width: Int = 128, _ height: Int = 64) -> CVPixelBuffer {
    picture(width, height) { [UInt8($0 * 255 / (width - 1)), UInt8($1 * 255 / (height - 1)), 128] }
}

private func pixel(_ buffer: CVPixelBuffer, _ x: Int, _ y: Int, plane: Int = 0, bytes: Int = 4) -> [Int] {
    CVPixelBufferLockBaseAddress(buffer, .readOnly)
    defer { CVPixelBufferUnlockBaseAddress(buffer, .readOnly) }
    let isPlanar = CVPixelBufferIsPlanar(buffer)
    let base = isPlanar ? CVPixelBufferGetBaseAddressOfPlane(buffer, plane)! : CVPixelBufferGetBaseAddress(buffer)!
    let stride = isPlanar ? CVPixelBufferGetBytesPerRowOfPlane(buffer, plane) : CVPixelBufferGetBytesPerRow(buffer)
    return (0..<bytes).map { Int(base.load(fromByteOffset: y * stride + x * bytes + $0, as: UInt8.self)) }
}

private func near(_ value: [Int], _ expected: [Int], within tolerance: Int = 3) -> Bool {
    value.count == expected.count && zip(value, expected).allSatisfy { abs($0 - $1) <= tolerance }
}

private func attachment(_ buffer: CVPixelBuffer, _ key: CFString) -> NSObject? {
    CVBufferCopyAttachment(buffer, key, nil) as? NSObject
}

private func property(_ session: CFTypeRef, _ key: CFString) -> (status: OSStatus, value: NSObject?) {
    var value: CFTypeRef?
    let status = VTSessionCopyProperty(session, key: key, allocator: nil, valueOut: &value)
    return (status, value as? NSObject)
}

private func transferSession(_ properties: [CFString: Any] = [:]) -> VTPixelTransferSession {
    var made: VTPixelTransferSession?
    precondition(VTPixelTransferSessionCreate(allocator: nil, pixelTransferSessionOut: &made) == noErr)
    precondition(VTSessionSetProperties(made!, propertyDictionary: properties as NSDictionary) == noErr)
    return made!
}

private func transfer(_ source: CVPixelBuffer, to destination: CVPixelBuffer, _ properties: [CFString: Any] = [:]) -> CVPixelBuffer {
    let session = transferSession(properties)
    precondition(VTPixelTransferSessionTransferImage(session, from: source, to: destination) == noErr)
    VTPixelTransferSessionInvalidate(session)
    return destination
}

/// What a pixel transfer session does, by its C functions. The system's passes too.
func runPixelTransferTests() {
    // Color.
    let red = picture(16, 16) { _, _ in [0, 0, 255] }
    let video = transfer(red, to: buffer(kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange, 16, 16))
    precondition(near(pixel(video, 4, 4, bytes: 1) + pixel(video, 2, 2, plane: 1, bytes: 2), [63, 102, 241]))
    precondition(attachment(video, kCVImageBufferYCbCrMatrixKey) == kCVImageBufferYCbCrMatrix_ITU_R_709_2 as NSObject)
    let older = transfer(red, to: buffer(kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange, 16, 16),
                         [kVTPixelTransferPropertyKey_DestinationYCbCrMatrix: kCVImageBufferYCbCrMatrix_ITU_R_601_4])
    precondition(near(pixel(older, 4, 4, bytes: 1) + pixel(older, 2, 2, plane: 1, bytes: 2), [81, 90, 240]))
    precondition(attachment(older, kCVImageBufferYCbCrMatrixKey) == kCVImageBufferYCbCrMatrix_ITU_R_601_4 as NSObject)
    let back = transfer(older, to: buffer(kCVPixelFormatType_32BGRA, 16, 16))
    precondition(near(pixel(back, 4, 4), [0, 0, 254, 255]))
    precondition(attachment(back, kCVImageBufferAlphaChannelIsOpaque) == kCFBooleanTrue as NSObject)

    let wide: [CFString: Any] = [
        kVTPixelTransferPropertyKey_DestinationColorPrimaries: kCVImageBufferColorPrimaries_ITU_R_2020,
        kVTPixelTransferPropertyKey_DestinationTransferFunction: kCVImageBufferTransferFunction_ITU_R_2020,
    ]
    precondition(near(pixel(transfer(red, to: buffer(kCVPixelFormatType_32BGRA, 16, 16), wide), 4, 4), [0, 0, 255, 255], within: 0))
    CVBufferSetAttachment(red, kCVImageBufferColorPrimariesKey, kCVImageBufferColorPrimaries_ITU_R_709_2, .shouldPropagate)
    CVBufferSetAttachment(red, kCVImageBufferTransferFunctionKey, kCVImageBufferTransferFunction_ITU_R_709_2, .shouldPropagate)
    let converted = transfer(red, to: buffer(kCVPixelFormatType_32BGRA, 16, 16), wide)
    precondition(near(pixel(converted, 4, 4), [31, 65, 201, 255]))
    precondition(attachment(converted, kCVImageBufferColorPrimariesKey) == kCVImageBufferColorPrimaries_ITU_R_2020 as NSObject)
    precondition(attachment(converted, kCVImageBufferTransferFunctionKey) == kCVImageBufferTransferFunction_ITU_R_709_2 as NSObject)

    // Shape.
    let trimmed = transfer(gradient(), to: buffer(kCVPixelFormatType_32BGRA, 64, 64), [kVTPixelTransferPropertyKey_ScalingMode: kVTScalingMode_Trim])
    precondition(near(pixel(trimmed, 0, 0), [64, 0, 128, 255]) && near(pixel(trimmed, 63, 63), [190, 255, 128, 255]))
    let boxed = transfer(gradient(), to: buffer(kCVPixelFormatType_32BGRA, 64, 64), [
        kVTPixelTransferPropertyKey_ScalingMode: kVTScalingMode_Letterbox,
        kVTPixelTransferPropertyKey_DestinationCleanAperture: [
            kCVImageBufferCleanApertureWidthKey: 32, kCVImageBufferCleanApertureHeightKey: 32,
            kCVImageBufferCleanApertureHorizontalOffsetKey: 0, kCVImageBufferCleanApertureVerticalOffsetKey: 0,
        ] as NSDictionary,
    ])
    precondition(pixel(boxed, 15, 30)[2] == 0 && pixel(boxed, 16, 30)[2] > 100 && pixel(boxed, 47, 30)[2] > 100 && pixel(boxed, 48, 30)[2] == 0)
    precondition(pixel(boxed, 30, 23)[2] == 0 && pixel(boxed, 30, 24)[2] > 100 && pixel(boxed, 30, 39)[2] > 100 && pixel(boxed, 30, 40)[2] == 0)
    precondition((attachment(boxed, kCVImageBufferCleanApertureKey) as! NSDictionary)[kCVImageBufferCleanApertureWidthKey] as! NSNumber == 32)

    let shaped = gradient()
    CVBufferSetAttachment(shaped, kCVImageBufferCleanApertureKey, [
        kCVImageBufferCleanApertureWidthKey: 64, kCVImageBufferCleanApertureHeightKey: 32,
        kCVImageBufferCleanApertureHorizontalOffsetKey: 8, kCVImageBufferCleanApertureVerticalOffsetKey: 4,
    ] as NSDictionary, .shouldPropagate)
    CVBufferSetAttachment(shaped, kCVImageBufferPixelAspectRatioKey, [
        kCVImageBufferPixelAspectRatioHorizontalSpacingKey: 2, kCVImageBufferPixelAspectRatioVerticalSpacingKey: 1,
    ] as NSDictionary, .shouldPropagate)
    let stretched = transfer(shaped, to: buffer(kCVPixelFormatType_32BGRA, 64, 64))
    precondition(attachment(stretched, kCVImageBufferCleanApertureKey) == [
        kCVImageBufferCleanApertureWidthKey: 32, kCVImageBufferCleanApertureHeightKey: 32,
        kCVImageBufferCleanApertureHorizontalOffsetKey: 4, kCVImageBufferCleanApertureVerticalOffsetKey: 4,
    ] as NSDictionary)
    precondition(attachment(stretched, kCVImageBufferPixelAspectRatioKey) == [
        kCVImageBufferPixelAspectRatioHorizontalSpacingKey: 4, kCVImageBufferPixelAspectRatioVerticalSpacingKey: 1,
    ] as NSDictionary)
    let cropped = transfer(shaped, to: buffer(kCVPixelFormatType_32BGRA, 64, 64),
                           [kVTPixelTransferPropertyKey_ScalingMode: kVTScalingMode_CropSourceToCleanAperture])
    precondition(near(pixel(cropped, 0, 0), [80, 80, 128, 255]))
    precondition(attachment(cropped, kCVImageBufferCleanApertureKey) == nil && attachment(cropped, kCVImageBufferPixelAspectRatioKey) == nil)

    // Properties and errors.
    let session = transferSession()
    precondition(CFGetTypeID(session) == VTPixelTransferSessionGetTypeID())
    var supported: CFDictionary?
    precondition(VTSessionCopySupportedPropertyDictionary(session, supportedPropertyDictionaryOut: &supported) == noErr)
    let descriptions = supported as! [String: [String: Any]]
    precondition(descriptions[kVTPixelTransferPropertyKey_ScalingMode as String]?[kVTPropertySupportedValueListKey as String] as? [String]
        == ["Normal", "CropSourceToCleanAperture", "Letterbox", "Trim"])
    precondition(descriptions[kVTPixelTransferPropertyKey_RealTime as String] == nil)
    precondition(property(session, kVTPixelTransferPropertyKey_ScalingMode) == (noErr, nil))
    precondition(VTSessionSetProperty(session, key: kVTPixelTransferPropertyKey_ScalingMode, value: "Bogus" as CFString) == noErr)
    precondition(property(session, kVTPixelTransferPropertyKey_ScalingMode) == (noErr, "Bogus" as NSString))
    precondition(VTPixelTransferSessionTransferImage(session, from: gradient(), to: buffer(kCVPixelFormatType_32BGRA, 128, 64)) == noErr)
    precondition(VTSessionSetProperty(session, key: kVTPixelTransferPropertyKey_RealTime, value: kCFBooleanTrue) == noErr)
    precondition(VTSessionSetProperty(session, key: kVTPixelTransferPropertyKey_RealTime, value: 1 as NSNumber) == kVTParameterErr)
    precondition(VTSessionSetProperty(session, key: kVTPixelTransferPropertyKey_DestinationColorPrimaries, value: 4 as NSNumber) == kVTParameterErr)
    precondition(VTSessionSetProperty(session, key: "Nothing" as CFString, value: kCFBooleanTrue) == kVTPropertyNotSupportedErr)
    precondition(property(session, "Nothing" as CFString).status == kVTPropertyNotSupportedErr)
    precondition(VTPixelTransferSessionTransferImage(session, from: gradient(), to: buffer(kCVPixelFormatType_14Bayer_GRBG, 64, 64))
        == kVTPixelTransferNotSupportedErr)
    VTPixelTransferSessionInvalidate(session)
    precondition(VTPixelTransferSessionTransferImage(session, from: gradient(), to: buffer(kCVPixelFormatType_32BGRA, 64, 64)) == kVTInvalidSessionErr)
    precondition(property(session, kVTPixelTransferPropertyKey_ScalingMode).status == kVTInvalidSessionErr)
}

private func rotationSession(_ rotation: CFString) -> VTPixelRotationSession {
    var made: VTPixelRotationSession?
    precondition(VTPixelRotationSessionCreate(nil, &made) == noErr)
    precondition(VTSessionSetProperty(made!, key: kVTPixelRotationPropertyKey_Rotation, value: rotation) == noErr)
    return made!
}

/// What a pixel rotation session does, by its C functions. The system's passes too.
func runPixelRotationTests() {
    let session = rotationSession(kVTRotation_CW90)
    precondition(CFGetTypeID(session) == VTPixelRotationSessionGetTypeID())
    let source = gradient()
    CVBufferSetAttachment(source, kCVImageBufferColorPrimariesKey, kCVImageBufferColorPrimaries_P3_D65, .shouldPropagate)
    CVBufferSetAttachment(source, kCVImageBufferPixelAspectRatioKey, [
        kCVImageBufferPixelAspectRatioHorizontalSpacingKey: 4, kCVImageBufferPixelAspectRatioVerticalSpacingKey: 3,
    ] as NSDictionary, .shouldPropagate)
    let turned = buffer(kCVPixelFormatType_32BGRA, 64, 128)
    precondition(VTPixelRotationSessionRotateImage(session, source, turned) == noErr)
    precondition(pixel(turned, 0, 0) == [0, 255, 128, 255] && pixel(turned, 63, 0) == [0, 0, 128, 255] && pixel(turned, 63, 127) == [255, 0, 128, 255])
    precondition(attachment(turned, kCVImageBufferColorPrimariesKey) == kCVImageBufferColorPrimaries_P3_D65 as NSObject)
    precondition(attachment(turned, kCVImageBufferPixelAspectRatioKey) == nil)
    precondition(VTSessionSetProperty(session, key: kVTPixelRotationPropertyKey_FlipHorizontalOrientation, value: kCFBooleanTrue) == noErr)
    precondition(VTPixelRotationSessionRotateImage(session, source, turned) == noErr)
    precondition(pixel(turned, 0, 0) == [0, 0, 128, 255] && pixel(turned, 63, 0) == [0, 255, 128, 255])

    let square = buffer(kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange, 64, 64)
    precondition(VTPixelRotationSessionRotateImage(session, source, square) == noErr)
    precondition(attachment(square, kCVImageBufferYCbCrMatrixKey) == kCVImageBufferYCbCrMatrix_ITU_R_709_2 as NSObject)
    precondition(VTPixelRotationSessionRotateImage(session, source, buffer(kCVPixelFormatType_14Bayer_GRBG, 64, 128)) == kVTPixelRotationNotSupportedErr)

    precondition(property(session, kVTPixelRotationPropertyKey_Rotation).value == kVTRotation_CW90 as NSObject)
    precondition(property(session, kVTPixelRotationPropertyKey_FlipVerticalOrientation).value == kCFBooleanFalse as NSObject)
    precondition(VTSessionSetProperty(session, key: kVTPixelRotationPropertyKey_Rotation, value: "45" as CFString) == kVTParameterErr)
    precondition(VTSessionSetProperty(session, key: kVTPixelRotationPropertyKey_FlipVerticalOrientation, value: 1 as NSNumber) == kVTParameterErr)
    precondition(VTSessionSetProperty(session, key: kVTPixelRotationPropertyKey_Rotation, value: nil) == noErr)
    precondition(property(session, kVTPixelRotationPropertyKey_Rotation).value == kVTRotation_0 as NSObject)
    VTPixelRotationSessionInvalidate(session)
    precondition(VTPixelRotationSessionRotateImage(session, source, turned) == kVTInvalidSessionErr)
}
