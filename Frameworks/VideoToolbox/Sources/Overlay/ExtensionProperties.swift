import CoreMedia
import CoreVideo
import Foundation
import VideoToolboxPrivate

/// Describes the media extension that decodes a format. No session here uses extensions, so it always throws
/// `kVTCouldNotFindExtensionErr`.
@available(macOS 15.0, *)
@available(iOS, unavailable)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
@available(visionOS, unavailable)
public func VTVideoDecoderExtensionProperties(_ formatDesc: CMFormatDescription) throws -> [VTExtensionPropertiesKey : Any] {
    throw NSError(domain: NSOSStatusErrorDomain, code: Int(Status.couldNotFindExtension.rawValue))
}
