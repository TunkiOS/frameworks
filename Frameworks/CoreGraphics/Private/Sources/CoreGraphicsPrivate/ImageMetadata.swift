#if canImport(FoundationEssentials)
import FoundationEssentials
#else
import Foundation
#endif

/// Brightness metadata shared by the native and provider image objects.
public struct ImageMetadata: Equatable, Sendable {
    /// Peak brightness relative to SDR white, or zero when unknown.
    public let headroom: Float
    /// Average light level relative to SDR white, or zero when unknown.
    public let averageLightLevel: Float

    /// Creates metadata, validating explicit headroom against the color space.
    public init?(space: ColorSpaceDescriptor?, isMask: Bool, headroom: Float? = nil, averageLightLevel: Float = 0) {
        guard averageLightLevel.isFinite, averageLightLevel >= 0 else { return nil }
        if let headroom {
            guard headroom.isFinite, headroom >= 0,
                  headroom == 0 || headroom >= 1,
                  headroom <= 1 || (space?.usesExtendedRange == true || space?.isHDR == true) else { return nil }
            self.headroom = headroom
        } else if isMask {
            self.headroom = 0
        } else if space?.isHDR == true {
            self.headroom = 1000 / 203
        } else {
            self.headroom = space?.usesExtendedRange == true ? 0 : 1
        }
        // The public light-level value is expressed in units of SDR reference
        // white, with one-nit precision. Verified by creating copies on macOS
        // 27.0.1 and querying the recorded average light level.
        self.averageLightLevel = (averageLightLevel * 203).rounded() / 203
    }

    /// Estimates brightness for extended-range RGB data from its decoded samples.
    public static func measured(layout: ImagePixelLayout, data: Data, space: ColorSpaceDescriptor?,
                                decode: [Double]?) -> (headroom: Float, averageLightLevel: Float) {
        guard let space, space.model == 1, space.usesExtendedRange || space.isHDR,
              data.count >= layout.minimumDataBytes else { return (0, 0) }
        return data.withUnsafeBytes { source in
            var peak = 1.0
            var sum = 0.0
            var count = 0
            for y in 0..<layout.height {
                for x in 0..<layout.width {
                    guard let pixel = layout.components(source, x: x, y: y, decode: decode),
                          pixel.color.count == 3, pixel.color.allSatisfy({ $0.isFinite }) else { continue }
                    peak = max(peak, pixel.color.max()!)
                    sum += 0.2126 * pixel.color[0] + 0.7152 * pixel.color[1] + 0.0722 * pixel.color[2]
                    count += 1
                }
            }
            guard count > 0 else { return (0, 0) }
            return (Float(peak), max(0, Float(sum / Double(count) * 203).rounded() / 203))
        }
    }

    /// Whether the known peak brightness exceeds SDR reference white.
    public var shouldToneMap: Bool { headroom > 1 }
}
