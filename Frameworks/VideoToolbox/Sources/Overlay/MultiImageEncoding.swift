import CoreMedia
import CoreVideo
import Foundation
import VideoToolboxPrivate

/// Encodes pictures that go together, whose sample or error goes to a closure. No codec here keeps
/// them, so it's always an error.
@available(macOS 14.0, iOS 17.0, visionOS 1.0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
public func VTCompressionSessionEncodeMultiImageFrame(_ session: VTCompressionSession, taggedBuffers: [CMTaggedBuffer], presentationTimeStamp: CMTime, duration: CMTime, frameProperties: CFDictionary?, infoFlagsOut: UnsafeMutablePointer<VTEncodeInfoFlags>?, outputHandler: @escaping @Sendable (OSStatus, VTEncodeInfoFlags, CMSampleBuffer?) -> Void) -> OSStatus {
    status { () throws(Status) in
        guard let session = session as AnyObject as? CompressionSession else { throw .parameter }
        try session.encodeGroup(count: taggedBuffers.count, output: .handler(outputHandler))
        infoFlagsOut?.pointee = .asynchronous
    }
}
