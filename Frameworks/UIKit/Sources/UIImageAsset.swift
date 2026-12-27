import Foundation
import CoreGraphics

// Image assets: images of one picture registered for trait collections, and
// the pick of the one that best fits a trait collection.

/// The images of an asset with the traits each was registered for.
final class ImageAssetRecord {
    var entries: [(traits: UITraitCollection, image: UIImage)] = []
    /// The name that tells the asset from others, in archives too.
    var name = UUID().uuidString
}

extension UITraitCollection {
    /// The traits an asset tells images apart by, other than the display
    /// scale: each is 0 (unspecified) or a value.
    fileprivate var assetTraits: [Int] {
        [userInterfaceIdiom.rawValue + 1, userInterfaceStyle.rawValue, layoutDirection.rawValue + 1,
         horizontalSizeClass.rawValue, verticalSizeClass.rawValue, displayGamut.rawValue + 1,
         accessibilityContrast.rawValue + 1, legibilityWeight.rawValue + 1]
    }
}

/// The keys of an asset's archive: the system's, and the traits each image was registered for, which its images' own
/// do not always tell.
private enum Key {
    static let name = "UIImageAssetName"
    static let hasImages = "UIImageAssetHasRegisteredImages"
    static let images = "UIImageAssetRegisteredImages"
    static let traits = "UIImageAssetTraits"
}

@objc @implementation
extension UIImageAsset {
    @nonobjc final let assetRecord = ImageAssetRecord()

    @objc override init() { super.init() }

    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        if let name = coder.decodeObject(of: NSString.self, forKey: Key.name) as String? { assetRecord.name = name }
        let images = coder.decodeObject(of: [NSArray.self, UIImage.self], forKey: Key.images) as? [UIImage] ?? []
        let traits = coder.decodeObject(of: [NSArray.self, UITraitCollection.self], forKey: Key.traits) as? [UITraitCollection] ?? []
        for (index, image) in images.enumerated() {
            register(image, with: index < traits.count ? traits[index] : image.traitCollection)
        }
    }

    @objc class var supportsSecureCoding: Bool { true }

    @objc(encodeWithCoder:) public func encode(with coder: NSCoder) {
        coder.encode(assetRecord.name, forKey: Key.name)
        coder.encode(!assetRecord.entries.isEmpty, forKey: Key.hasImages)
        guard !assetRecord.entries.isEmpty else { return }
        coder.encode(assetRecord.entries.map(\.image) as NSArray, forKey: Key.images)
        coder.encode(assetRecord.entries.map(\.traits) as NSArray, forKey: Key.traits)
    }

    /// QUIRK: an asset read from an archive is equal to the one written;
    /// observed on Mac Catalyst 27.0, pinned by runValueArchivingTests.
    @objc(_compatIsEqual:) private func compatIsEqual(_ object: Any?) -> Bool {
        (object as? UIImageAsset)?.assetRecord.name == assetRecord.name
    }

    /// The same for equal assets.
    @objc(_compatHash) private func compatHash() -> Int { assetRecord.name.hashValue }

    @objc(imageWithConfiguration:) func image(with configuration: UIImage.Configuration) -> UIImage {
        let found = image(with: configuration.traitCollection ?? UITraitCollection())
        return found.cgImage == nil && found.ciImage == nil ? found : found.withConfiguration(configuration)
    }

    @objc(registerImage:withConfiguration:) func register(_ image: UIImage, with configuration: UIImage.Configuration) {
        register(image, with: configuration.traitCollection ?? UITraitCollection())
    }

    @objc(unregisterImageWithConfiguration:) func unregisterImage(with configuration: UIImage.Configuration) {
        unregister(imageWith: configuration.traitCollection ?? UITraitCollection())
    }

    /// QUIRK: the image handed back is a copy that belongs to the asset, at
    /// the registered scale nearest the traits' (the screen's when they give
    /// none), and an empty image when nothing fits; observed on Mac Catalyst
    /// 27.0, pinned by runImageExtrasTests.
    @objc(imageWithTraitCollection:) func image(with traitCollection: UITraitCollection) -> UIImage {
        let wanted = traitCollection.assetTraits
        let fitting = assetRecord.entries.filter { entry in
            zip(entry.traits.assetTraits, wanted).allSatisfy { $0 == 0 || $0 == $1 }
        }
        let scale = traitCollection.displayScale > 0 ? traitCollection.displayScale : UIScreen.main.scale
        func distance(_ entry: (traits: UITraitCollection, image: UIImage)) -> (CGFloat, Int) {
            let own = entry.traits.displayScale > 0 ? entry.traits.displayScale : entry.image.scale
            // Scales at or below the wanted one come first, nearest first.
            let gap = own <= scale ? scale - own : 100 + own - scale
            return (gap, -entry.traits.assetTraits.filter { $0 != 0 }.count)
        }
        guard let best = fitting.min(by: { distance($0) < distance($1) }) else { return UIImage() }
        return best.image.variant { $0.asset = self }
    }

    @objc(registerImage:withTraitCollection:) func register(_ image: UIImage, with traitCollection: UITraitCollection) {
        unregister(imageWith: traitCollection)
        assetRecord.entries.append((traitCollection, image.variant { $0.asset = nil }))
    }

    @objc(unregisterImageWithTraitCollection:) func unregister(imageWith traitCollection: UITraitCollection) {
        let traits = traitCollection.assetTraits
        assetRecord.entries.removeAll { $0.traits.assetTraits == traits && $0.traits.displayScale == traitCollection.displayScale }
    }
}
