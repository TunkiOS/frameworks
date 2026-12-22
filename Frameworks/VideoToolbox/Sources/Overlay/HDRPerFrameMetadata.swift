import CoreMedia
import CoreVideo
import Foundation
import VideoToolboxPrivate

/// Makes the metadata of each picture of a high dynamic range video. Nothing here can, so making a
/// session throws.
@available(macOS 15.0, iOS 18.0, tvOS 18.0, visionOS 2.0, *)
@available(watchOS, unavailable)
public class VTHDRPerFrameMetadataGenerationSession {
  /// The kinds of metadata.
  // QUIRK: the raw value is 1, which the interface doesn't show. Observed by reading it on macOS
  // 27.0.1; runMetadataTests pins it.
  public enum HDRFormat : Int, Sendable {
    /// Dolby Vision's.
    case dolbyVision = 1
    /// The type of the raw values.
    @available(macOS 15.0, iOS 18.0, tvOS 18.0, visionOS 2.0, *)
    @available(watchOS, unavailable)
    public typealias RawValue = Int
    /// The format with a raw value, if there is one.
    public init?(rawValue: Int) {
      switch rawValue {
      case 1: self = .dolbyVision
      default: return nil
      }
    }
    /// The number that stands for it.
    public var rawValue: Int {
      switch self {
      case .dolbyVision: 1
      }
    }
  }

  /// Throws: a wrong parameter for a frame rate that isn't positive, and otherwise that there is no generator.
  public init(framesPerSecond: Float, hdrFormats: [VTHDRPerFrameMetadataGenerationSession.HDRFormat]? = nil) throws {
    do {
      try checkHDRMetadataSession(framesPerSecond: framesPerSecond)
    } catch {
      throw statusError(error)
    }
  }

  /// Attaches the metadata of a picture to its buffer.
  public func attachMetadata(to: CVPixelBuffer, sceneChange: Bool = false) throws {
    throw statusError(Status.invalidSession)
  }
}

@available(*, unavailable)
extension VTHDRPerFrameMetadataGenerationSession : Sendable {
}
