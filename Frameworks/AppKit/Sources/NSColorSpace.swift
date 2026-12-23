import AppKitPrivate
import ColorSync
import CoreGraphics
import Foundation

private final class ColorSpaceStorage {
    var space: CGColorSpace?
    var profile: ColorSyncProfile?
    var descriptor: StandardColorSpace?
}

@objc @implementation
extension NSColorSpace {
    @nonobjc private var storage = ColorSpaceStorage()

    /// Makes an unspecified color space.
    @objc override init() { super.init() }

    /// Creates a color space from ICC data.
    @objc(initWithICCProfileData:)
    convenience init?(iccProfileData data: Data) {
        guard let space = CGColorSpace(iccData: data as CFData) else { return nil }
        self.init(cgColorSpace: space)
    }

    /// Creates a color space from the supplied ColorSync profile.
    @objc(initWithColorSyncProfile:)
    convenience init?(colorSyncProfile profile: UnsafeMutableRawPointer) {
        let value = Unmanaged<ColorSyncProfile>.fromOpaque(profile).takeUnretainedValue()
        guard let data = ColorSyncProfileCopyData(value, nil)?.takeRetainedValue() else { return nil }
        self.init(iccProfileData: data as Data)
        storage.profile = value
    }

    /// Creates an AppKit color space around a Core Graphics color space.
    @objc(initWithCGColorSpace:)
    init?(cgColorSpace space: CGColorSpace) {
        super.init()
        storage.space = space
        storage.descriptor = (space.name as String?).flatMap(StandardColorSpace.init(rawValue:))
    }

    /// Reconstructs a color space from its archive.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        if let number = coder.archivedInteger("NSSpaceID") ?? coder.archivedInteger("NSID"),
           let descriptor = StandardColorSpace(archiveNumber: number) {
            storage.descriptor = descriptor
            storage.space = Self.makeCGSpace(descriptor)
        } else if let data = coder.decodeObject(of: NSData.self, forKey: "NSICC") as Data? {
            storage.space = CGColorSpace(iccData: data as CFData)
        }
        guard storage.space != nil else { return nil }
    }

    /// Encodes the built-in space or its ICC profile using secure objects.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        if let descriptor = storage.descriptor {
            let (number, isNewer) = descriptor.archiveNumber
            coder.encode(number, forKey: isNewer ? "NSSpaceID" : "NSID")
        } else if let data = iccProfileData {
            coder.encode(data as NSData, forKey: "NSICC")
        }
    }

    /// Whether the other object is a color space of the same colors.
    @objc(isEqual:) public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? NSColorSpace else { return false }
        if self === other { return true }
        guard let space = storage.space, let otherSpace = other.storage.space else { return false }
        return storage.descriptor == other.storage.descriptor && (storage.descriptor != nil || CFEqual(space, otherSpace))
    }

    /// Equal color spaces have equal hashes.
    @objc public override var hash: Int { storage.descriptor?.hashValue ?? storage.space.map { Int(bitPattern: CFHash($0)) } ?? 0 }

    /// Color-space archives accept only secure coding objects.
    @objc class var supportsSecureCoding: Bool { true }

    /// The ICC profile, where Core Graphics supplies one.
    @objc(ICCProfileData) var iccProfileData: Data? { storage.space?.copyICCData() as Data? }

    /// A ColorSync profile valid for the lifetime of this color space.
    @objc var colorSyncProfile: UnsafeMutableRawPointer? {
        if storage.profile == nil, let data = iccProfileData {
            storage.profile = ColorSyncProfileCreate(data as CFData, nil)?.takeRetainedValue()
        }
        return storage.profile.map { Unmanaged.passUnretained($0).toOpaque() }
    }

    /// The underlying Core Graphics color space.
    @objc(CGColorSpace) var cgColorSpace: CGColorSpace? { storage.space }

    /// Color components in this space, excluding alpha.
    @objc var numberOfColorComponents: Int { storage.space?.numberOfComponents ?? 0 }

    /// The model of the underlying color space.
    @objc var colorSpaceModel: NSColorSpace.Model {
        NSColorSpace.Model(rawValue: Int(storage.space?.model.rawValue ?? -1)) ?? .unknown
    }

    /// A display name derived from the space or its profile.
    @objc var localizedName: String? {
        if let descriptor = storage.descriptor { return descriptor.name }
        return storage.space?.name as String?
    }

    @nonobjc private static func makeCGSpace(_ descriptor: StandardColorSpace) -> CGColorSpace? {
        switch descriptor {
        case .deviceGray: return CGColorSpaceCreateDeviceGray()
        case .deviceRGB: return CGColorSpaceCreateDeviceRGB()
        case .deviceCMYK: return CGColorSpaceCreateDeviceCMYK()
        default: return CGColorSpace(name: descriptor.rawValue as CFString)
        }
    }

    private enum Shared {
        nonisolated(unsafe) static let spaces: [StandardColorSpace: NSColorSpace] = Dictionary(uniqueKeysWithValues:
            StandardColorSpace.allCases.compactMap { descriptor in
                guard let space = NSColorSpace.makeCGSpace(descriptor), let result = NSColorSpace(cgColorSpace: space) else { return nil }
                result.storage.descriptor = descriptor
                return (descriptor, result)
            })
    }

    @nonobjc private static func standard(_ value: StandardColorSpace) -> NSColorSpace {
        Shared.spaces[value] ?? NSColorSpace()
    }

    /// Lists the built-in available spaces of the requested model.
    @objc(availableColorSpacesWithModel:)
    class func availableColorSpaces(with model: NSColorSpace.Model) -> [NSColorSpace] {
        StandardColorSpace.allCases.filter { model == .unknown || $0.model == model.rawValue }.map(standard)
    }

    /// Standard sRGB.
    @objc(sRGBColorSpace) class var sRGB: NSColorSpace { standard(.sRGB) }
    /// Generic grayscale with gamma 2.2.
    @objc(genericGamma22GrayColorSpace) class var genericGamma22Gray: NSColorSpace { standard(.genericGamma22Gray) }
    /// Extended sRGB.
    @objc(extendedSRGBColorSpace) class var extendedSRGB: NSColorSpace { standard(.extendedSRGB) }
    /// Extended grayscale.
    @objc(extendedGenericGamma22GrayColorSpace) class var extendedGenericGamma22Gray: NSColorSpace { standard(.extendedGenericGamma22Gray) }
    /// Display P3.
    @objc(displayP3ColorSpace) class var displayP3: NSColorSpace { standard(.displayP3) }
    /// Adobe RGB (1998).
    @objc(adobeRGB1998ColorSpace) class var adobeRGB1998: NSColorSpace { standard(.adobeRGB1998) }
    /// Generic RGB.
    @objc(genericRGBColorSpace) class var genericRGB: NSColorSpace { standard(.genericRGB) }
    /// Generic grayscale.
    @objc(genericGrayColorSpace) class var genericGray: NSColorSpace { standard(.genericGray) }
    /// Generic CMYK.
    @objc(genericCMYKColorSpace) class var genericCMYK: NSColorSpace { standard(.genericCMYK) }
    /// Device RGB.
    @objc(deviceRGBColorSpace) class var deviceRGB: NSColorSpace { standard(.deviceRGB) }
    /// Device grayscale.
    @objc(deviceGrayColorSpace) class var deviceGray: NSColorSpace { standard(.deviceGray) }
    /// Device CMYK.
    @objc(deviceCMYKColorSpace) class var deviceCMYK: NSColorSpace { standard(.deviceCMYK) }
}
