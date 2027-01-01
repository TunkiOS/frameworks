import Foundation
import UIKit

// Images beyond their pixels, as the system's Mac Catalyst 27.0 UIKit
// makes them: animations, baselines, configurations, assets, caps,
// right-to-left flipping, thumbnails, item providers and archives.

private func solidImage(_ size: CGSize, scale: CGFloat) -> UIImage {
    let format = UIGraphicsImageRendererFormat()
    format.scale = scale
    return UIGraphicsImageRenderer(size: size, format: format).image { context in
        UIColor.red.setFill()
        context.fill(CGRect(origin: .zero, size: size))
    }
}

func runImageExtrasTests() {
    for (label, image) in [("actions", UIImage.actions), ("add", UIImage.add), ("remove", UIImage.remove),
                           ("checkmark", UIImage.checkmark), ("strokedCheckmark", UIImage.strokedCheckmark)] {
        check(image.size == CGSize(width: 20, height: 20) && image.scale == 2, "\(label) is 20 points square at scale 2")
        check(image.isSymbolImage && image.symbolConfiguration != nil, "\(label) is a symbol")
        check(image.__hasBaseline && image.__baselineOffsetFromBottom == 4, "\(label) has its baseline 4 points up")
        check(image.alignmentRectInsets == UIEdgeInsets(top: -0.5, left: 0, bottom: 0.5, right: 0), "\(label)'s alignment insets")
    }

    let one = solidImage(CGSize(width: 10, height: 10), scale: 1)
    let two = solidImage(CGSize(width: 10, height: 10), scale: 1)
    let animated = UIImage.animatedImage(with: [one, two, one], duration: 2)
    check(animated?.size == CGSize(width: 10, height: 10) && animated?.scale == 1, "an animation has its first frame's size")
    check(animated?.images?.count == 3 && animated?.duration == 2, "and its frames and duration")
    check(animated?.cgImage === one.cgImage, "and the first frame's pixels")
    check(UIImage.animatedImage(with: [], duration: 1) == nil, "no frames make no animation")

    check(one.images == nil && one.duration == 0, "a plain image does not animate")
    check(!one.isSymbolImage && one.symbolConfiguration == nil, "nor is a symbol")
    check(one.configuration?.traitCollection?.displayScale == 1 && one.traitCollection.displayScale == 1, "its traits are its scale")
    check(one.imageAsset != nil, "it has an asset of its own")
    check(!one.__hasBaseline && one.__baselineOffsetFromBottom == 0, "and no baseline")
    let based = one.withBaselineOffset(fromBottom: 3)
    check(based.__hasBaseline && based.__baselineOffsetFromBottom == 3, "a baseline can be given")
    check(!based.imageWithoutBaseline().__hasBaseline, "and taken away")
    check(one.withConfiguration(UIImage.SymbolConfiguration(pointSize: 20)) !== one, "configuring makes a new image")
    testReplacedConfigurations(one)

    let caps = solidImage(CGSize(width: 10, height: 10), scale: 1).stretchableImage(withLeftCapWidth: 3, topCapHeight: 4)
    check(caps.leftCapWidth == 3 && caps.topCapHeight == 4, "stretchable caps are kept")
    check(caps.capInsets == UIEdgeInsets(top: 4, left: 3, bottom: 5, right: 6), "the far caps take all but a point")
    check(caps.resizingMode == .stretch, "and they stretch")
    let resizable = one.resizableImage(withCapInsets: UIEdgeInsets(top: 2, left: 1, bottom: 0, right: 0))
    check(resizable.leftCapWidth == 1 && resizable.topCapHeight == 2, "the cap widths of resizable images")

    let flipped = one.imageFlippedForRightToLeftLayoutDirection()
    check(flipped.flipsForRightToLeftLayoutDirection && flipped !== one && flipped.imageOrientation == .up, "a right-to-left image is a new image")
    check(!one.flipsForRightToLeftLayoutDirection, "the original is not")

    let wide = solidImage(CGSize(width: 20, height: 5), scale: 2)
    check(wide.imageRendererFormat.scale == 2 && !wide.imageRendererFormat.opaque && wide.imageRendererFormat.preferredRange == .unspecified,
          "an image's renderer format has its scale")
    check(!wide.isHighDynamicRange && wide.imageRestrictedToStandardDynamicRange() === wide, "images are of the standard range")
    let thumbnail = wide.preparingThumbnail(of: CGSize(width: 5, height: 5))
    check(thumbnail?.size == CGSize(width: 5, height: 1) && thumbnail?.scale == 2, "a thumbnail fits the size, at the image's scale")
    check(wide.preparingThumbnail(of: CGSize(width: 40, height: 40))?.size == CGSize(width: 40, height: 10), "or grows to fit it")
    check(wide.preparingForDisplay()?.size == wide.size, "an image prepared for display keeps its size")

    check(UIImage.readableTypeIdentifiersForItemProvider.prefix(5) == ["com.apple.uikit.image", "public.heic", "public.png", "public.tiff", "public.jpeg"],
          "images are read from the archive type and image files")
    check(UIImage.writableTypeIdentifiersForItemProvider == ["com.apple.uikit.image", "public.heic", "public.png", "public.jpeg"],
          "and written as the archive type, HEIC, PNG and JPEG")
    check(wide.preferredPresentationSizeForItemProvider == wide.size, "an item is shown at the image's size")

    if let archive = try? NSKeyedArchiver.archivedData(withRootObject: wide, requiringSecureCoding: true),
       let back = try? NSKeyedUnarchiver.unarchivedObject(ofClass: UIImage.self, from: archive) {
        check(back.size == wide.size && back.scale == 2, "an archived image keeps its size and scale")
    } else {
        check(false, "an image can be archived")
    }

    let asset = UIImageAsset()
    check(asset.image(with: UITraitCollection(displayScale: 2)).size == .zero, "an empty asset gives an empty image")
    let small = solidImage(CGSize(width: 4, height: 4), scale: 1)
    let large = solidImage(CGSize(width: 4, height: 4), scale: 2)
    asset.register(small, with: UITraitCollection(displayScale: 1))
    asset.register(large, with: UITraitCollection(displayScale: 2))
    let picked = asset.image(with: UITraitCollection(displayScale: 2))
    check(picked.scale == 2 && picked !== large && picked.imageAsset === asset, "an asset gives a copy of the image of the scale, its own")
    check(asset.image(with: UITraitCollection(displayScale: 3)).scale == 2, "a larger scale gets the nearest below")
    check(asset.image(with: UITraitCollection(displayScale: 1)).scale == 1, "and a smaller one its own")
    let single = UIImageAsset()
    single.register(large, with: UITraitCollection(displayScale: 2))
    single.unregister(imageWith: UITraitCollection(displayScale: 2))
    check(single.image(with: UITraitCollection(displayScale: 2)).size == .zero, "an image taken out is no longer picked")
    let dark = solidImage(CGSize(width: 4, height: 4), scale: 2)
    asset.register(dark, with: UITraitCollection(traitsFrom: [UITraitCollection(displayScale: 2), UITraitCollection(userInterfaceStyle: .dark)]))
    check(asset.image(with: UITraitCollection(traitsFrom: [UITraitCollection(displayScale: 2), UITraitCollection(userInterfaceStyle: .dark)])).cgImage === dark.cgImage,
          "an appearance picks its own image")

    check(UIImage.SymbolWeight.bold.fontWeight() == .bold && UIImage.SymbolWeight.unspecified.fontWeight() == .regular,
          "symbol weights have font weights")
    check(UIFont.Weight.semibold.symbolWeight() == .semibold && UIFont.Weight(0.1).symbolWeight() == .regular,
          "and font weights the nearest symbol weight")

    let sized = UIImage.SymbolConfiguration(pointSize: 20, weight: .bold, scale: .large)
    if let data = try? NSKeyedArchiver.archivedData(withRootObject: sized, requiringSecureCoding: true),
       let back = try? NSKeyedUnarchiver.unarchivedObject(ofClass: UIImage.SymbolConfiguration.self, from: data) {
        check(back == sized, "a symbol configuration survives an archive")
    } else {
        check(false, "a symbol configuration can be archived")
    }
    check(UIImage.SymbolConfiguration(font: .systemFont(ofSize: 17, weight: .semibold)) == UIImage.SymbolConfiguration(pointSize: 17, weight: .semibold),
          "a font gives its size and weight")
    check(UIImage.SymbolConfiguration(textStyle: .body) == UIImage.SymbolConfiguration(textStyle: .body)
          && UIImage.SymbolConfiguration(textStyle: .body) != UIImage.SymbolConfiguration(textStyle: .body, scale: .small),
          "text style configurations are equal by style and scale")

    let path = UIBezierPath()
    path.move(to: CGPoint(x: 1, y: 2))
    path.addLine(to: CGPoint(x: 3, y: 4))
    path.addCurve(to: CGPoint(x: 9, y: 10), controlPoint1: CGPoint(x: 11, y: 12), controlPoint2: CGPoint(x: 13, y: 14))
    path.close()
    path.lineWidth = 3
    path.lineCapStyle = .round
    path.usesEvenOddFillRule = true
    if let data = try? NSKeyedArchiver.archivedData(withRootObject: path, requiringSecureCoding: true),
       let back = try? NSKeyedUnarchiver.unarchivedObject(ofClass: UIBezierPath.self, from: data) {
        check(back.bounds == path.bounds && back.lineWidth == 3 && back.lineCapStyle == .round && back.usesEvenOddFillRule,
              "a Bezier path survives an archive with its attributes")
    } else {
        check(false, "a Bezier path can be archived")
    }

    let configuration = __UIImageReaderConfiguration()
    check(configuration.prefersHighDynamicRange && !configuration.preparesImagesForDisplay
          && configuration.preferredThumbnailSize == .zero && configuration.pixelsPerInch == 0, "a reader configuration's defaults")
    if let png = solidImage(CGSize(width: 40, height: 20), scale: 1).pngData() {
        check(__UIImageReader.default === __UIImageReader.default, "the default reader is shared")
        let read: UIImage? = __UIImageReader.default.image(with: png)
        check(read?.size == CGSize(width: 40, height: 20), "a reader reads data")
        configuration.preferredThumbnailSize = CGSize(width: 10, height: 10)
        let reader = __UIImageReader(configuration: configuration)
        let fitted: UIImage? = reader.image(with: png)
        check(fitted?.size == CGSize(width: 10, height: 5), "and fits a thumbnail size")
        check(reader.configuration !== configuration, "a reader keeps a copy of its configuration")
    }
    let nothing: UIImage? = __UIImageReader.default.image(with: Data())
    check(nothing == nil, "no image in empty data")
}

/// The configurations of an image that is no symbol, and of a symbol, after others are given and applied.
private func testReplacedConfigurations(_ plain: UIImage) {
    let sized = UIImage.SymbolConfiguration(pointSize: 20), bold = UIImage.SymbolConfiguration(weight: .bold)
    let dark = UITraitCollection(userInterfaceStyle: .dark).imageConfiguration
    func says(_ image: UIImage?, _ kind: UIImage.Configuration.Type, _ size: Bool, _ weight: Bool, _ what: String) {
        guard let configuration = image?.configuration else { return check(false, what) }
        let text = configuration.description
        check(type(of: configuration) == kind && text.contains("pointSize=20") == size && text.contains("weight=Bold") == weight, "\(what): \(text)")
    }
    let image = plain.withConfiguration(sized)
    says(image, UIImage.SymbolConfiguration.self, true, false, "QUIRK: an image that is no symbol takes a symbol's configuration")
    says(image.withConfiguration(bold), UIImage.SymbolConfiguration.self, false, true, "a configuration replaces the one before")
    says(image.applyingSymbolConfiguration(bold), UIImage.SymbolConfiguration.self, true, true, "one applied is laid over it")
    says(image.withConfiguration(dark), UIImage.Configuration.self, false, false, "one of traits leaves no symbol's")
    check(image.withConfiguration(dark).configuration?.traitCollection?.userInterfaceStyle == .dark, "and has the traits")
    says(plain.withConfiguration(dark).applyingSymbolConfiguration(sized), UIImage.SymbolConfiguration.self, true, false, "a symbol's applied over traits")
    check(dark.applying(sized).description == dark.description, "QUIRK: a configuration that is not a symbol's takes no size")
    let star = UIImage(systemName: "star")?.withConfiguration(sized)
    says(star, UIImage.SymbolConfiguration.self, true, false, "a symbol of a size")
    says(star?.withConfiguration(bold), UIImage.SymbolConfiguration.self, false, true, "the next takes the size away")
    says(star?.applyingSymbolConfiguration(bold), UIImage.SymbolConfiguration.self, true, true, "one applied does not")
    says(star?.withConfiguration(dark), UIImage.SymbolConfiguration.self, false, false, "and a symbol's stays a symbol's")
}
