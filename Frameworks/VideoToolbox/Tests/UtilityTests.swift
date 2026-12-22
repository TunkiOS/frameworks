import CoreGraphics
import CoreMedia
import CoreVideo
import Foundation
import VideoToolbox

private func buffer(_ type: OSType, _ planes: [[UInt8]]) -> CVPixelBuffer {
    var made: CVPixelBuffer?
    precondition(CVPixelBufferCreate(nil, 16, 8, type, nil, &made) == kCVReturnSuccess)
    let buffer = made!
    CVPixelBufferLockBaseAddress(buffer, [])
    for (index, element) in planes.enumerated() {
        let isPlanar = CVPixelBufferIsPlanar(buffer)
        let base = isPlanar ? CVPixelBufferGetBaseAddressOfPlane(buffer, index)! : CVPixelBufferGetBaseAddress(buffer)!
        let row = isPlanar ? CVPixelBufferGetBytesPerRowOfPlane(buffer, index) : CVPixelBufferGetBytesPerRow(buffer)
        let rows = isPlanar ? CVPixelBufferGetHeightOfPlane(buffer, index) : 8
        for offset in 0..<row * rows { base.storeBytes(of: element[offset % row % element.count], toByteOffset: offset, as: UInt8.self) }
    }
    CVPixelBufferUnlockBaseAddress(buffer, [])
    return buffer
}

private func image(_ buffer: CVPixelBuffer) -> (status: OSStatus, image: CGImage?) {
    var image: CGImage?
    let status = VTCreateCGImageFromCVPixelBuffer(buffer, options: nil, imageOut: &image)
    return (status, image)
}

private func runImageTests() {
    for (type, info) in [(kCVPixelFormatType_32BGRA, 8194), (kCVPixelFormatType_32ARGB, 16386)] as [(OSType, UInt32)] {
        let buffer = buffer(type, [[10, 20, 30, 40, 50, 60, 70, 80]]), image = image(buffer).image!
        precondition(image.width == 16 && image.height == 8 && image.bitsPerComponent == 8 && image.bitsPerPixel == 32)
        precondition(image.bytesPerRow == CVPixelBufferGetBytesPerRow(buffer) && image.bitmapInfo.rawValue == info && image.shouldInterpolate)
        precondition(image.colorSpace?.name == CGColorSpace.sRGB)
        precondition([UInt8]((image.dataProvider!.data! as Data).prefix(8)) == [10, 20, 30, 40, 50, 60, 70, 80])
    }
    let wide = CGColorSpace(name: CGColorSpace.displayP3)!, tagged = buffer(kCVPixelFormatType_32BGRA, [[0]])
    CVBufferSetAttachment(tagged, kCVImageBufferCGColorSpaceKey, wide, .shouldPropagate)
    precondition(image(tagged).image!.colorSpace == wide)

    func isNear(_ type: OSType, _ planes: [[UInt8]], matrix: CFString? = nil, _ expected: [Int]) -> Bool {
        let buffer = buffer(type, planes)
        if let matrix { CVBufferSetAttachment(buffer, kCVImageBufferYCbCrMatrixKey, matrix, .shouldPropagate) }
        let image = image(buffer).image!
        precondition(image.bitmapInfo.rawValue == 8198)
        return zip(image.dataProvider!.data! as Data, expected).allSatisfy { abs(Int($0) - $1) <= 1 }
    }
    let hd = [60, 85, 155, 255], planes: [[UInt8]] = [[100], [110, 160]]
    precondition(isNear(kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange, planes, hd))
    precondition(isNear(kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange, planes, matrix: kCVImageBufferYCbCrMatrix_ITU_R_601_4, [61, 79, 149, 255]))
    precondition(isNear(kCVPixelFormatType_420YpCbCr8Planar, [[100], [110], [160]], hd))
    precondition(isNear(kCVPixelFormatType_422YpCbCr8, [[110, 100, 160, 100]], hd))
    precondition(isNear(kCVPixelFormatType_422YpCbCr8_yuvs, [[100, 110, 100, 160]], hd))
    precondition(isNear(kCVPixelFormatType_OneComponent8, [[100]], [100, 100, 100, 255]))

    let deep = image(buffer(kCVPixelFormatType_64ARGB, [[0xFF, 0xFF, 0x80, 0, 0x40, 0, 0x20, 0]])).image!
    precondition(deep.bitsPerComponent == 16 && deep.bitsPerPixel == 64 && deep.bitmapInfo.rawValue == 4353)
    for type in [kCVPixelFormatType_24RGB, kCVPixelFormatType_48RGB, kCVPixelFormatType_TwoComponent8] {
        let made = image(buffer(type, [[0]]))
        precondition(made.status == kVTParameterErr && made.image == nil)
    }
}

func runUtilityTests() {
    runImageTests()
    VTRegisterSupplementalVideoDecoderIfAvailable(kCMVideoCodecType_VP9)
    VTRegisterSupplementalVideoDecoderIfAvailable(0)
    #if os(macOS)
    VTRegisterProfessionalVideoWorkflowVideoDecoders()
    VTRegisterProfessionalVideoWorkflowVideoEncoders()
    var description: CMVideoFormatDescription?
    CMVideoFormatDescriptionCreate(allocator: nil, codecType: kCMVideoCodecType_H264, width: 64, height: 32, extensions: nil, formatDescriptionOut: &description)
    var properties: CFDictionary?
    precondition(__VTCopyVideoDecoderExtensionProperties(description!, &properties) == kVTCouldNotFindExtensionErr && properties == nil)
    do {
        _ = try VTVideoDecoderExtensionProperties(description!)
        preconditionFailure("there is no extension")
    } catch {
        precondition((error as NSError).domain == NSOSStatusErrorDomain && (error as NSError).code == Int(kVTCouldNotFindExtensionErr))
    }
    #endif
}
