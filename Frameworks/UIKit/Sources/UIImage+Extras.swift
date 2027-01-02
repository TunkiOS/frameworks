import Foundation
import CoreGraphics
import CoreImage
import UniformTypeIdentifiers
import UIKitPrivate

// Images beyond their pixels: Core Image images, animations, baselines,
// configurations and assets, right-to-left flipping, prepared copies, the
// system's simple symbols, item providers and the old stretchable caps.

@objc(UIImageExtras) @implementation
extension UIImage {
    @objc(imageWithCIImage:) class func image(ciImage: CIImage) -> UIImage { UIImage(ciImage: ciImage, scale: 1, orientation: .up) }

    @objc(imageWithCIImage:scale:orientation:) class func image(ciImage: CIImage, scale: CGFloat, orientation: UIImage.Orientation) -> UIImage {
        UIImage(ciImage: ciImage, scale: scale, orientation: orientation)
    }

    @objc(initWithCIImage:) convenience init(ciImage: CIImage) { self.init(ciImage: ciImage, scale: 1, orientation: .up) }

    @objc(initWithCIImage:scale:orientation:) convenience init(ciImage: CIImage, scale: CGFloat, orientation: UIImage.Orientation) {
        self.init()
        record.ciImage = ciImage
        record.scale = scale > 0 ? scale : 1
        record.orientation = orientation
    }

    @objc(CIImage) var ciImage: CIImage? { record.ciImage }

    /// An image that shows others in turn.
    /// QUIRK: with no time, or less, each has a thirtieth of a second; observed on Mac Catalyst 27.0, pinned by runImageDrawingTests.
    @objc(animatedImageWithImages:duration:) class func animatedImage(with images: [UIImage], duration: TimeInterval) -> UIImage? {
        guard let first = images.first else { return nil }
        let made = first.variant { _ in }
        made.record.images = images
        made.record.duration = duration > 0 ? duration : Double(images.count) / 30
        return made
    }

    @objc(animatedImageNamed:duration:) class func animatedImageNamed(_ name: String, duration: TimeInterval) -> UIImage? {
        animatedImage(with: frames(named: name), duration: duration)
    }

    @objc(animatedResizableImageNamed:capInsets:duration:) class func animatedResizableImageNamed(_ name: String, capInsets: UIEdgeInsets, duration: TimeInterval) -> UIImage? {
        animatedResizableImageNamed(name, capInsets: capInsets, resizingMode: .tile, duration: duration)
    }

    @objc(animatedResizableImageNamed:capInsets:resizingMode:duration:) class func animatedResizableImageNamed(_ name: String, capInsets: UIEdgeInsets, resizingMode: UIImage.ResizingMode, duration: TimeInterval) -> UIImage? {
        let frames = frames(named: name).map { $0.resizableImage(withCapInsets: capInsets, resizingMode: resizingMode) }
        return animatedImage(with: frames, duration: duration)
    }

    @objc var images: [UIImage]? { record.images }

    @objc var duration: TimeInterval { record.duration }

    @objc(baselineOffsetFromBottom) var __baselineOffsetFromBottom: CGFloat { record.baseline ?? 0 }

    @objc(hasBaseline) var __hasBaseline: Bool { record.baseline != nil }

    @objc(imageWithBaselineOffsetFromBottom:) func withBaselineOffset(fromBottom baselineOffset: CGFloat) -> UIImage {
        variant { $0.baseline = baselineOffset }
    }

    @objc func imageWithoutBaseline() -> UIImage { variant { $0.baseline = nil } }

    @objc(symbolImage) var isSymbolImage: Bool { @objc(isSymbolImage) get { record.isSymbol } }

    @objc var configuration: UIImage.Configuration? {
        filledConfiguration ?? UIImage.Configuration(traitCollection: UITraitCollection(displayScale: scale))
    }

    /// The configuration a symbol has, and any other image that was given one, with the traits it leaves out.
    ///
    /// QUIRK: an image fills in what its configuration does not say of the idiom, the screen, the size classes, the style, the
    /// direction, the text size and the contrast from the traits that are current when it is given, and drops every other
    /// trait; observed on Mac Catalyst 27.0, pinned by runConfiguredImageTests.
    @nonobjc final var filledConfiguration: UIImage.Configuration? {
        guard let given = record.configuration ?? (isSymbolImage ? UIImage.SymbolConfiguration() : nil) else { return nil }
        let kept = [TraitID.idiom, TraitID.scale, TraitID.gamut, TraitID.horizontal, TraitID.vertical, TraitID.style, TraitID.direction,
                    TraitID.contentSize, TraitID.contrast]
        let current = (record.configuredUnder ?? .current).values, own = given.record.traits?.values ?? TraitValues()
        return given.withTraitCollection(UITraitCollection(values: current.overlaid(with: own).only(kept)))
    }

    /// The image with the configuration in place of the one it has. A symbol's stays a symbol's configuration.
    ///
    /// QUIRK: another image's is of the kind it is given; observed on Mac Catalyst 27.0, pinned by runImageExtrasTests.
    @objc(imageWithConfiguration:) func withConfiguration(_ configuration: UIImage.Configuration) -> UIImage {
        configured(isSymbolImage && !(configuration is UIImage.SymbolConfiguration) ? UIImage.SymbolConfiguration().applying(configuration) : configuration)
    }

    /// A copy that has the configuration as it is.
    @nonobjc private final func configured(_ configuration: UIImage.Configuration) -> UIImage {
        // A drawn symbol is drawn again for the new size, scale and weight,
        // keeping how this image is rendered.
        if let name = record.symbolName, let drawn = SymbolImages.image(named: name, configuration: configuration) {
            return drawn.variant { made in
                made.renderingMode = record.renderingMode
                made.tintColor = record.tintColor
                made.flipsForRightToLeft = record.flipsForRightToLeft
                made.configuration = configuration
            }
        }
        return variant { $0.configuration = configuration }
    }

    /// The configuration, when it is a symbol's: also of an image that is none and was given one.
    @objc var symbolConfiguration: UIImage.SymbolConfiguration? { filledConfiguration as? UIImage.SymbolConfiguration }

    /// The image with the values the configuration sets laid over those of the symbol configuration it has.
    @objc(imageByApplyingSymbolConfiguration:) func applyingSymbolConfiguration(_ configuration: UIImage.SymbolConfiguration) -> UIImage? {
        configured((record.configuration as? UIImage.SymbolConfiguration ?? UIImage.SymbolConfiguration()).applying(configuration))
    }

    /// The traits of the configuration, or the image's scale alone when it has none.
    @objc var traitCollection: UITraitCollection { filledConfiguration?.traitCollection ?? UITraitCollection(displayScale: scale) }

    /// QUIRK: an image not made by an asset gets one of its own the first
    /// time it is asked; observed on Mac Catalyst 27.0, pinned by runImageExtrasTests.
    @objc var imageAsset: UIImageAsset? {
        if let asset = record.asset { return asset }
        return record.asset(orMake: {
            let asset = UIImageAsset()
            asset.register(variant { $0.asset = nil }, with: traitCollection)
            return asset
        })
    }

    @objc var imageRendererFormat: UIGraphicsImageRendererFormat {
        let format = UIGraphicsImageRendererFormat()
        format.scale = scale
        format.opaque = false
        format.preferredRange = .unspecified
        return format
    }

    @objc func imageFlippedForRightToLeftLayoutDirection() -> UIImage { variant { $0.flipsForRightToLeft = true } }

    @objc var flipsForRightToLeftLayoutDirection: Bool { record.flipsForRightToLeft }

    @objc var isHighDynamicRange: Bool { false }

    @objc func imageRestrictedToStandardDynamicRange() -> UIImage { self }

    @objc(imageByPreparingForDisplay) func preparingForDisplay() -> UIImage? {
        guard drawableImage != nil else { return nil }
        return redrawn(longSide: nil)
    }

    @objc(prepareForDisplayWithCompletionHandler:) func prepareForDisplay(completionHandler: @escaping @Sendable (UIImage?) -> Void) {
        DispatchQueue.global(qos: .userInitiated).async { completionHandler(self.preparingForDisplay()) }
    }

    /// The image again, smaller or larger.
    /// QUIRK: its longer side is as long as the longer one of the size, which the other need not fit, in pixels rounded up, and the other
    /// one's pixels are rounded down, to one at least. Observed on Mac Catalyst 27.0, pinned by runImageDrawingTests.
    @objc(imageByPreparingThumbnailOfSize:) func preparingThumbnail(of size: CGSize) -> UIImage? {
        guard drawableImage != nil, self.size.width > 0, self.size.height > 0, max(size.width, size.height) > 0 else { return nil }
        return redrawn(longSide: max(size.width, size.height))
    }

    @objc(prepareThumbnailOfSize:completionHandler:) func prepareThumbnail(of size: CGSize, completionHandler: @escaping @Sendable (UIImage?) -> Void) {
        DispatchQueue.global(qos: .userInitiated).async { completionHandler(self.preparingThumbnail(of: size)) }
    }

    @objc(imageNamed:inBundle:withConfiguration:) class func image(named name: String, in bundle: Bundle?, with configuration: UIImage.Configuration?) -> UIImage? {
        guard let found = UIImage(named: name, in: bundle, compatibleWith: configuration?.traitCollection) else { return nil }
        return configuration.map { found.withConfiguration($0) } ?? found
    }

    @objc(imageNamed:inBundle:variableValue:withConfiguration:) class func image(named name: String, in bundle: Bundle?, variableValue value: Double, configuration: UIImage.Configuration?) -> UIImage? {
        image(named: name, in: bundle, with: configuration)
    }

    @objc(systemImageNamed:withConfiguration:) class func image(systemName name: String, withConfiguration configuration: UIImage.Configuration?) -> UIImage? {
        if let registered = ImageFiles.symbol(name) {
            return configuration.map { registered.withConfiguration($0) } ?? registered
        }
        return SymbolImages.image(named: name, configuration: configuration)
    }

    @objc(systemImageNamed:compatibleWithTraitCollection:) class func image(systemName name: String, compatibleWith traitCollection: UITraitCollection?) -> UIImage? {
        image(systemName: name, withConfiguration: traitCollection.map { UIImage.Configuration(traitCollection: $0) })
    }

    @objc(systemImageNamed:variableValue:withConfiguration:) class func image(systemName name: String, variableValue value: Double, configuration: UIImage.Configuration?) -> UIImage? {
        image(systemName: name, withConfiguration: configuration)
    }
}

extension UIImage {
    /// The frames of an animation: the files of the name followed by a number
    /// from 0 or 1 upward, until one is missing.
    @nonobjc static func frames(named name: String) -> [UIImage] {
        var frames: [UIImage] = []
        var index = UIImage(named: "\(name)0") == nil ? 1 : 0
        while let frame = UIImage(named: "\(name)\(index)") {
            frames.append(frame)
            index += 1
        }
        return frames
    }

    /// The image with its pixels drawn into a new bitmap, as long on its longer side as asked, or as it is; all its other values stay.
    @nonobjc private func redrawn(longSide: CGFloat?) -> UIImage? {
        guard let image = drawableImage else { return nil }
        let (width, height) = (CGFloat(image.width), CGFloat(image.height)), longer = max(width, height)
        let long = longSide.map { ($0 * scale).rounded(.up) } ?? longer
        // Multiplied first: 100 times 0.29 is less than 29.
        let pixels = CGSize(width: max((width * long / longer).rounded(.down), 1), height: max((height * long / longer).rounded(.down), 1))
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let drawn = UIGraphicsImageRenderer(size: pixels, format: format).image { context in
            context.cgContext.translateBy(x: 0, y: pixels.height)
            context.cgContext.scaleBy(x: 1, y: -1)
            context.cgContext.draw(image, in: CGRect(origin: .zero, size: pixels))
        }
        return variant { made in
            (made.cgImage, made.ciImage) = (drawn.cgImage, nil)
            guard longSide != nil else { return }
            // QUIRK: a thumbnail's caps are half of the image's share, at every size; observed with images of scale 1, 2 and 3 at
            // seven sizes on Mac Catalyst 27.0, pinned by runThumbnailCapTests.
            let caps = made.capInsets, across = pixels.width / width, down = pixels.height / height
            made.capInsets = UIEdgeInsets(top: caps.top * down / 2, left: caps.left * across / 2, bottom: caps.bottom * down / 2, right: caps.right * across / 2)
            made.baseline = made.baseline.map { $0 * down }
        }
    }
}

/// A plain glyph standing for one of the system's simple symbols.
private enum SimpleSymbol {
    case actions, add, remove, checkmark, strokedCheckmark

    var name: String {
        switch self {
        case .actions: return "ellipsis.circle"
        case .add: return "plus"
        case .remove: return "minus"
        case .checkmark: return "checkmark"
        case .strokedCheckmark: return "checkmark"
        }
    }

    /// A 20-point symbol image, drawn here since the system's symbols are
    /// not part of this library.
    /// QUIRK: each is 20 by 20 points at scale 2 with a baseline 4 points up
    /// and alignment insets of half a point at top and bottom; observed on
    /// Mac Catalyst 27.0, pinned by runImageExtrasTests.
    var image: UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 2
        let drawn = UIGraphicsImageRenderer(size: CGSize(width: 20, height: 20), format: format).image { context in
            let cg = context.cgContext
            cg.setStrokeColor(UIColor.black.cgColor)
            cg.setFillColor(UIColor.black.cgColor)
            cg.setLineCap(.round)
            cg.setLineJoin(.round)
            cg.setLineWidth(self == .strokedCheckmark ? 3 : 2)
            switch self {
            case .actions:
                cg.strokeEllipse(in: CGRect(x: 1, y: 1, width: 18, height: 18))
                for x in [5.5, 9, 12.5] { cg.fillEllipse(in: CGRect(x: x, y: 9, width: 2, height: 2)) }
            case .add:
                cg.strokeLineSegments(between: [CGPoint(x: 10, y: 3), CGPoint(x: 10, y: 17), CGPoint(x: 3, y: 10), CGPoint(x: 17, y: 10)])
            case .remove:
                cg.strokeLineSegments(between: [CGPoint(x: 3, y: 10), CGPoint(x: 17, y: 10)])
            case .checkmark, .strokedCheckmark:
                cg.addLines(between: [CGPoint(x: 3, y: 11), CGPoint(x: 8, y: 16), CGPoint(x: 17, y: 4)])
                cg.strokePath()
            }
        }
        let made = drawn.withAlignmentRectInsets(UIEdgeInsets(top: -0.5, left: 0, bottom: 0.5, right: 0))
        made.record.isSymbol = true
        made.record.baseline = 4
        made.record.configuration = UIImage.SymbolConfiguration.configurationPreferringMulticolor()
        return made
    }
}

@objc(PreconfiguredSystemImages) @implementation
extension UIImage {
    @objc(actionsImage) class var actions: UIImage { ImageFiles.symbol(SimpleSymbol.actions.name) ?? SimpleSymbol.actions.image }

    @objc(addImage) class var add: UIImage { ImageFiles.symbol(SimpleSymbol.add.name) ?? SimpleSymbol.add.image }

    @objc(removeImage) class var remove: UIImage { ImageFiles.symbol(SimpleSymbol.remove.name) ?? SimpleSymbol.remove.image }

    @objc(checkmarkImage) class var checkmark: UIImage { ImageFiles.symbol(SimpleSymbol.checkmark.name) ?? SimpleSymbol.checkmark.image }

    @objc(strokedCheckmarkImage) class var strokedCheckmark: UIImage { SimpleSymbol.strokedCheckmark.image }
}

/// The type of an archived image, the first an item provider offers.
private let imageTypeIdentifier = "com.apple.uikit.image"

@objc(NSItemProvider) @implementation
extension UIImage {
    /// QUIRK: images are read from the archive type and then from every image
    /// file type the system decodes, HEIC, PNG, TIFF and JPEG first; observed
    /// on Mac Catalyst 27.0, pinned by runImageExtrasTests.
    @objc class var readableTypeIdentifiersForItemProvider: [String] {
        var types = [imageTypeIdentifier, UTType.heic.identifier, UTType.png.identifier, UTType.tiff.identifier, UTType.jpeg.identifier]
        for identifier in CGImageSourceCopyTypeIdentifiers() as? [String] ?? [] where !types.contains(identifier) {
            types.append(identifier)
        }
        return types
    }

    @objc class var writableTypeIdentifiersForItemProvider: [String] {
        [imageTypeIdentifier, UTType.heic.identifier, UTType.png.identifier, UTType.jpeg.identifier]
    }

    @objc(objectWithItemProviderData:typeIdentifier:error:)
    class func object(withItemProviderData data: Data, typeIdentifier: String) throws -> Self {
        let image: UIImage?
        if typeIdentifier == imageTypeIdentifier {
            image = try NSKeyedUnarchiver.unarchivedObject(ofClass: UIImage.self, from: data)
        } else {
            image = UIImage(data: data)
        }
        guard let image else { throw CocoaError(.coderReadCorrupt) }
        let made = (self as NSObject.Type).init() as! Self
        made.record.take(from: image.record)
        return made
    }

    /// Gives the image's archive or file at once; there is no progress to report.
    @objc(loadDataWithTypeIdentifier:forItemProviderCompletionHandler:)
    func loadData(withTypeIdentifier typeIdentifier: String,
                  forItemProviderCompletionHandler completionHandler: @escaping @Sendable (Data?, (any Error)?) -> Void) -> Progress? {
        let data: Data?
        switch typeIdentifier {
        case imageTypeIdentifier: data = try? NSKeyedArchiver.archivedData(withRootObject: self, requiringSecureCoding: true)
        case UTType.heic.identifier: data = ImageFiles.encode(self, type: .heic, quality: nil)
        case UTType.png.identifier: data = ImageFiles.encode(self, type: .png, quality: nil)
        case UTType.jpeg.identifier: data = ImageFiles.encode(self, type: .jpeg, quality: 0.9)
        default: data = nil
        }
        completionHandler(data, data == nil ? CocoaError(.fileWriteUnknown) : nil)
        return nil
    }

    @objc var preferredPresentationSizeForItemProvider: CGSize { size }
}

@objc(UIImageDeprecated) @implementation
extension UIImage {
    /// QUIRK: the far caps take all but one point of what the near caps leave;
    /// observed on Mac Catalyst 27.0, pinned by runImageExtrasTests.
    @objc(stretchableImageWithLeftCapWidth:topCapHeight:) func stretchableImage(withLeftCapWidth leftCapWidth: Int, topCapHeight: Int) -> UIImage {
        let left = CGFloat(leftCapWidth), top = CGFloat(topCapHeight)
        let insets = UIEdgeInsets(top: top, left: left,
                                  bottom: top > 0 ? max(0, size.height - top - 1) : 0,
                                  right: left > 0 ? max(0, size.width - left - 1) : 0)
        return resizableImage(withCapInsets: insets, resizingMode: .stretch)
    }

    @objc var leftCapWidth: Int { Int(capInsets.left) }

    @objc var topCapHeight: Int { Int(capInsets.top) }
}

@_cdecl("UIImageHEICRepresentation")
public func _compatHEICRepresentation(_ image: UIImage) -> NSData? {
    ImageFiles.encode(image, type: .heic, quality: nil) as NSData?
}

/// The font weights of the symbol weights, from ultralight to black.
private let symbolFontWeights: [UIFont.Weight] = [.ultraLight, .thin, .light, .regular, .medium, .semibold, .bold, .heavy, .black]

@_cdecl("UIFontWeightForImageSymbolWeight")
public func _compatFontWeight(forImageSymbolWeight symbolWeight: Int) -> CGFloat {
    let index = symbolWeight - 1
    return symbolFontWeights.indices.contains(index) ? symbolFontWeights[index].rawValue : UIFont.Weight.regular.rawValue
}

@_cdecl("UIImageSymbolWeightForFontWeight")
public func _compatImageSymbolWeight(forFontWeight fontWeight: CGFloat) -> Int {
    let nearest = symbolFontWeights.indices.min { abs(symbolFontWeights[$0].rawValue - fontWeight) < abs(symbolFontWeights[$1].rawValue - fontWeight) } ?? 3
    return nearest + 1
}
