import Foundation
import QuartzCorePrivate

@objc @implementation
extension CAEDRMetadata {
    @nonobjc private var metadata: EDRMetadataState = .hlg(ambientViewingEnvironment: nil)

    @objc override init() { super.init() }

    @nonobjc private final class func make(_ metadata: EDRMetadataState) -> CAEDRMetadata {
        let value = CAEDRMetadata()
        value.metadata = metadata
        return value
    }

    /// Creates metadata from HDR10 data messages.
    @objc(HDR10MetadataWithDisplayInfo:contentInfo:opticalOutputScale:)
    class func hdr10(displayInfo: Data?, contentInfo: Data?, opticalOutputScale: Float) -> CAEDRMetadata {
        make(.hdr10(display: displayInfo.map(Array.init), content: contentInfo.map(Array.init), opticalScale: opticalOutputScale))
    }

    /// Creates metadata using mastering-display luminance values.
    @objc(HDR10MetadataWithMinLuminance:maxLuminance:opticalOutputScale:)
    class func hdr10(minLuminance: Float, maxLuminance: Float, opticalOutputScale: Float) -> CAEDRMetadata {
        make(.luminance(minimum: minLuminance, maximum: maxLuminance, opticalScale: opticalOutputScale))
    }

    /// Creates HLG metadata with an ambient environment.
    @objc(HLGMetadataWithAmbientViewingEnvironment:)
    class func hlg(ambientViewingEnvironment: Data) -> CAEDRMetadata {
        make(.hlg(ambientViewingEnvironment: Array(ambientViewingEnvironment)))
    }

    /// Default HLG metadata.
    @objc(HLGMetadata) class var hlg: CAEDRMetadata { make(.hlg(ambientViewingEnvironment: nil)) }

    /// The display backend does not currently apply EDR metadata.
    @objc(available) class var isAvailable: Bool { @objc(isAvailable) get { false } }

    /// Metadata is immutable and can be copied by reference.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any { self }

    /// The archived values may be decoded securely.
    @objc class var supportsSecureCoding: Bool { true }

    /// Reads metadata from an archive.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        func bytes(_ key: String) -> [UInt8]? {
            (coder.decodeObject(of: NSData.self, forKey: key) as Data?).map(Array.init)
        }
        switch coder.decodeInteger(forKey: "kind") {
        case 0:
            metadata = .hdr10(display: bytes("display"), content: bytes("content"), opticalScale: coder.decodeFloat(forKey: "scale"))
        case 1:
            metadata = .luminance(minimum: coder.decodeFloat(forKey: "minimum"), maximum: coder.decodeFloat(forKey: "maximum"),
                                  opticalScale: coder.decodeFloat(forKey: "scale"))
        case 2:
            metadata = .hlg(ambientViewingEnvironment: bytes("ambient"))
        default: return nil
        }
    }

    /// Archives the original metadata data and luminance parameters.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        switch metadata {
        case let .hdr10(display, content, scale):
            coder.encode(0, forKey: "kind")
            if let display { coder.encode(Data(display), forKey: "display") }
            if let content { coder.encode(Data(content), forKey: "content") }
            coder.encode(scale, forKey: "scale")
        case let .luminance(minimum, maximum, scale):
            coder.encode(1, forKey: "kind")
            coder.encode(minimum, forKey: "minimum")
            coder.encode(maximum, forKey: "maximum")
            coder.encode(scale, forKey: "scale")
        case let .hlg(ambient):
            coder.encode(2, forKey: "kind")
            if let ambient { coder.encode(Data(ambient), forKey: "ambient") }
        @unknown default: break
        }
    }
}
