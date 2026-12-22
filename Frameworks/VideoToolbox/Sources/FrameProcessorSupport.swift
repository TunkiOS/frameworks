import CoreMedia
import CoreVideo
import Foundation
import VideoToolboxPrivate

extension CMVideoDimensions {
    init(_ size: FrameProcessorLimits.Size) { self.init(width: Int32(clamping: size.width), height: Int32(clamping: size.height)) }
}

/// Pixel buffer attributes for frames of a size, in the formats a processor takes, if it takes any.
func frameAttributes(_ size: FrameProcessorLimits.Size, _ limits: FrameProcessorLimits) -> [String: any Sendable] {
    var attributes: [String: any Sendable] = [
        kCVPixelBufferWidthKey as String: size.width, kCVPixelBufferHeightKey as String: size.height,
        kCVPixelBufferIOSurfacePropertiesKey as String: [String: Int](),
    ]
    if limits.isSupported { attributes[kCVPixelBufferPixelFormatTypeKey as String] = limits.pixelFormats }
    return attributes
}

/// Whether the frames beside a source are in its pixel format.
@available(macOS 15.4, iOS 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
func sharesFormat(_ source: VTFrameProcessorFrame, _ references: VTFrameProcessorFrame?...) -> Bool {
    FrameParameterRules.sharesFormat(source: source.pixelFormat, references: references.map { $0?.pixelFormat })
}
