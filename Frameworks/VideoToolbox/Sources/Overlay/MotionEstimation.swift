import CoreMedia
import CoreVideo
import Foundation
import VideoToolboxPrivate

/// Finds how the blocks of one picture moved since another.
@available(macOS 26.0, iOS 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
final public class VTMotionEstimationSession : Sendable {
  /// The blocks that each get a vector.
  // QUIRK: the raw values are the lengths of the sides, which the interface doesn't show. Observed
  // by reading them on macOS 27.0.1; runMotionEstimationTests pins them.
  public enum BlockSize : Int, Sendable {
    /// 16 pixels on each side.
    case blockSize16x16 = 16
    /// 4 pixels on each side.
    case blockSize4x4 = 4
    /// The type of the raw values.
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, visionOS 26.0, *)
    @available(watchOS, unavailable)
    public typealias RawValue = Int
    /// The size with a raw value, if there is one.
    public init?(rawValue: Int) {
      switch rawValue {
      case 16: self = .blockSize16x16
      case 4: self = .blockSize4x4
      default: return nil
      }
    }
    /// The number that stands for it.
    public var rawValue: Int {
      switch self {
      case .blockSize16x16: 16
      case .blockSize4x4: 4
      }
    }
  }

  /// What the session may count on for one estimate.
  public struct FrameFlags : OptionSet, Sendable {
    /// The flags' bits.
    public var rawValue: UInt32
    /// Flags with these bits.
    public init(rawValue: UInt32) { self.rawValue = rawValue }
    /// The next estimate compares with this one's current picture, so what was worked out of it is kept.
    public static let currentBufferWillBeNextReferenceBuffer = FrameFlags(rawValue: 1)
    /// What a literal of flags holds.
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, visionOS 26.0, *)
    @available(watchOS, unavailable)
    public typealias ArrayLiteralElement = VTMotionEstimationSession.FrameFlags
    /// What a set of flags holds.
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, visionOS 26.0, *)
    @available(watchOS, unavailable)
    public typealias Element = VTMotionEstimationSession.FrameFlags
    /// The type of the bits.
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, visionOS 26.0, *)
    @available(watchOS, unavailable)
    public typealias RawValue = UInt32
  }

  /// The result of an estimate.
  public struct Motion : Sendable {
    /// The storage of `motionVector`.
    public var _motionVector: CVReadOnlyPixelBuffer
    /// A pixel for each block: how far across and down its place in the reference is, in half precision.
    public var motionVector: CVReadOnlyPixelBuffer { _motionVector }
  }

  private let session: MotionEstimationSession

  /// Makes a session for pictures of a size; throws for a size it can't take.
  public init(width: UInt32, height: UInt32, motionVectorSize: VTMotionEstimationSession.BlockSize = .blockSize16x16, useMultiPassSearch: Bool = false, label: String? = nil) throws {
    do {
      session = try MotionEstimationSession(
        width: Int(width), height: Int(height), blockSize: motionVectorSize.rawValue, isExhaustive: useMultiPassSearch, label: label)
    } catch {
      throw statusError(error)
    }
  }

  deinit { session.invalidate() }

  /// The name the session was given.
  final public var label: String? { session.label }

  /// The size of the blocks.
  final public var motionVectorSize: VTMotionEstimationSession.BlockSize {
    get throws { session.estimator.blockSize == 4 ? .blockSize4x4 : .blockSize16x16 }
  }

  /// Whether the session searches more, and takes longer.
  final public var useMultiPassSearch: Bool { session.estimator.isExhaustive }

  /// The attributes of the pixel buffers the session reads best.
  final public var sourcePixelBufferAttributes: [String : any Sendable] {
    (try? session.sourceAttributes()) ?? [:]
  }

  /// Finds how `currentImage` moved from `referenceImage`.
  final public func motion(of currentImage: CVReadOnlyPixelBuffer, comparedTo referenceImage: CVReadOnlyPixelBuffer, flags: VTMotionEstimationSession.FrameFlags = .init(rawValue:0)) async throws -> VTMotionEstimationSession.Motion {
    let session = session
    return try await withCheckedThrowingContinuation { continuation in
      do {
        try currentImage.withUnsafeBuffer { current in
          try referenceImage.withUnsafeBuffer { reference in
            try session.estimate(
              reference: reference, current: current, keepsCurrent: flags.contains(.currentBufferWillBeNextReferenceBuffer)
            ) { result in
              switch result {
              case .success(let vectors):
                nonisolated(unsafe) let vectors = vectors
                continuation.resume(returning: Motion(_motionVector: CVReadOnlyPixelBuffer(unsafeBuffer: vectors)))
              case .failure(let error):
                continuation.resume(throwing: statusError(error))
              }
            }
          }
        }
      } catch {
        continuation.resume(throwing: statusError(error))
      }
    }
  }
}

/// The error Swift callers get for a status.
func statusError(_ error: any Error) -> any Error {
  guard let status = error as? Status else { return error }
  return NSError(domain: NSOSStatusErrorDomain, code: Int(status.rawValue))
}
