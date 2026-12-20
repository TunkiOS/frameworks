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

    /// Whether the known peak brightness exceeds SDR reference white.
    public var shouldToneMap: Bool { headroom > 1 }
}
