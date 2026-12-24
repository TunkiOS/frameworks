import Foundation
import ImageIO
import UIKit

// What reflection shows of an image reader and of its configuration, and how the values behave
// as a program sees them. The expected text and results were recorded from the system's UIKit on
// Mac Catalyst 27.0 by running this same code against it, with addresses masked.

/// The text with every hexadecimal address replaced by `0x`.
private func masked(_ text: String) -> String {
    text.replacingOccurrences(of: "0x[0-9a-f]+", with: "0x", options: .regularExpression)
}

/// The labels of a value's reflected children, in order.
private func labels(_ value: Any) -> [String] {
    Mirror(reflecting: value).children.map { $0.label ?? "" }
}

/// The reflected child of a value with a label.
private func child(_ value: Any, _ label: String) -> Any? {
    Mirror(reflecting: value).children.first { $0.label == label }?.value
}

/// The box a configuration's one field holds.
private func box(_ configuration: UIImageReader.Configuration) -> AnyObject? {
    child(configuration, "__impl").flatMap { child($0, "wrapper") } as AnyObject?
}

/// The Objective-C configuration in a configuration's box.
private func object(_ configuration: UIImageReader.Configuration) -> NSObject? {
    box(configuration).flatMap { child($0, "impl") } as? NSObject
}

/// The Objective-C configuration a reader keeps.
private func object(_ reader: UIImageReader) -> NSObject? {
    child(reader, "_config") as? NSObject
}

/// A reader's decoding options, each value as text: the keys and values are strings, numbers and
/// one dictionary of numbers.
private func options(_ reader: UIImageReader) -> [String: String] {
    guard let found = child(reader, "_imageOptions") as? [AnyHashable: Any] else { return [:] }
    var texts: [String: String] = [:]
    for (key, value) in found {
        guard let name = key.base as? String else { continue }
        if let inner = value as? [String: NSNumber] {
            texts[name] = "{" + inner.keys.sorted().map { "\($0): \(text(inner[$0]!))" }.joined(separator: ", ") + "}"
        } else if let number = value as? NSNumber {
            texts[name] = text(number)
        } else {
            texts[name] = "\(value)"
        }
    }
    return texts
}

/// A number as text: `true` or `false` for a Boolean object, else its digits.
private func text(_ number: NSNumber) -> String {
    CFGetTypeID(number) == CFBooleanGetTypeID() ? "\(number.boolValue)" : "\(number)"
}

/// A reader made with a changed default configuration.
private func reader(_ change: (inout UIImageReader.Configuration) -> Void) -> UIImageReader {
    var configuration = UIImageReader.Configuration()
    change(&configuration)
    return UIImageReader(configuration: configuration)
}

/// PNG data of a plain image with a size in pixels.
private func png(width: Int, height: Int) -> Data {
    let format = UIGraphicsImageRendererFormat()
    format.scale = 1
    let size = CGSize(width: width, height: height)
    return UIGraphicsImageRenderer(size: size, format: format).pngData { context in
        UIColor.red.setFill()
        context.fill(CGRect(origin: .zero, size: size))
    }
}

/// JPEG data of a plain image with a size in pixels, marked with one of the eight orientations
/// a file may have (1 is upright, 6 is turned right).
private func jpeg(width: Int, height: Int, orientation: Int) -> Data {
    let written = NSMutableData()
    guard let image = UIImage(data: png(width: width, height: height))?.cgImage,
          let destination = CGImageDestinationCreateWithData(written, "public.jpeg" as CFString, 1, nil) else { return Data() }
    CGImageDestinationAddImage(destination, image, [kCGImagePropertyOrientation: orientation] as CFDictionary)
    return CGImageDestinationFinalize(destination) ? written as Data : Data()
}

/// The size in pixels of the image a reader makes of data, or nil if it makes none.
private func pixels(_ reader: UIImageReader, _ data: Data) -> CGSize? {
    reader.image(data: data).map { CGSize(width: $0.size.width * $0.scale, height: $0.size.height * $0.scale) }
}

/// What reflection shows of a reader, and how its configuration and options behave.
private func testReader() {
    let highDynamicRange = ["kCGComputeHDRStats": "true", "kCGImageSourceDecodeRequest": "kCGImageSourceDecodeToHDR",
                            "kCGImageSourceDecodeRequestOptions": "{kCGGenerateFlexGTC: true}"]
    let caching = ["kCGImageSourceShouldCache": "true", "kCGImageSourceShouldCacheImmediately": "true"]
    func thumbnail(_ limit: UInt64) -> [String: String] {
        ["kCGImageSourceCreateThumbnailFromImageAlways": "true", "kCGImageSourceCreateThumbnailFromImageIfAbsent": "true",
         "kCGImageSourceCreateThumbnailWithTransform": "false", "kCGImageSourceThumbnailMaxPixelSize": "\(limit)"]
    }
    func both(_ a: [String: String], _ b: [String: String]) -> [String: String] { a.merging(b) { first, _ in first } }

    // Two stored fields: an Objective-C configuration and a dictionary of decoding options.
    var given = UIImageReader.Configuration()
    given.pixelsPerInch = 2
    let made = UIImageReader(configuration: given)
    check(labels(made) == ["_config", "_imageOptions"], "a reader's reflected fields: \(labels(made))")
    check(Mirror(reflecting: made).displayStyle == .struct, "a reader reflects as a struct")
    check(MemoryLayout<UIImageReader>.size == 16, "a reader is two references wide: \(MemoryLayout<UIImageReader>.size)")
    check(object(made).map { NSStringFromClass(type(of: $0)) } == "UIImageReaderConfiguration", "a reader holds an Objective-C configuration")
    check(child(made, "_config").map { String(reflecting: type(of: $0)) } == "UIImageReaderConfiguration", "the field is not optional")
    check(child(made, "_imageOptions").map { String(reflecting: type(of: $0)) } == "Swift.Dictionary<Swift.AnyHashable, Any>",
          "the options are a dictionary of anything")
    check(object(made) !== object(given), "a reader copies the object it is made with")
    let printed = masked(String(describing: made)), debugged = masked(String(reflecting: made))
    check(printed.hasPrefix("UIImageReader(_config: <UIImageReaderConfiguration: 0x>, _imageOptions: [") && printed.hasSuffix("])"),
          "a reader prints its fields: \(printed)")
    check(debugged.hasPrefix("UIKit.UIImageReader(_config: <UIImageReaderConfiguration: 0x>, _imageOptions: ["), "a reader's debug text: \(debugged)")
    check(printed.contains("AnyHashable(\"kCGImageSourceDecodeRequest\"): kCGImageSourceDecodeToHDR") && printed.contains("AnyHashable(\"kCGComputeHDRStats\"): 1"),
          "the options print with their keys: \(printed)")

    // The options follow the settings the reader is made with.
    check(options(made) == highDynamicRange, "the options of a default reader: \(options(made))")
    check(options(UIImageReader.default) == highDynamicRange, "the options of the shared reader")
    check(options(reader { $0.pixelsPerInch = 144 }) == highDynamicRange, "a resolution is not among the options")
    check(options(reader { $0.prefersHighDynamicRange = false }) == ["kCGComputeHDRStats": "true", "kCGImageSourceSkipMetadata": "true"],
          "the options without high dynamic range")
    check(options(reader { $0.preparesImagesForDisplay = true }) == both(highDynamicRange, caching), "the options for display")
    check(options(reader { $0.prefersHighDynamicRange = false; $0.preparesImagesForDisplay = true })
          == both(["kCGComputeHDRStats": "true", "kCGImageSourceSkipMetadata": "true"], caching), "the options for display without high dynamic range")
    check(options(reader { $0.preferredThumbnailSize = CGSize(width: 10, height: 12) }) == both(highDynamicRange, thumbnail(12)),
          "the options of a thumbnail size")
    check(options(reader { $0.preferredThumbnailSize = CGSize(width: 10.5, height: 3.25) }) == both(highDynamicRange, thumbnail(10)),
          "the limit is the longer side without its fraction")
    check(options(reader { $0.preferredThumbnailSize = CGSize(width: 0.25, height: 0.5) }) == both(highDynamicRange, thumbnail(0)),
          "a size below one pixel has a limit of nothing")
    check(options(reader { $0.preferredThumbnailSize = CGSize(width: 10, height: 0) }) == highDynamicRange
          && options(reader { $0.preferredThumbnailSize = CGSize(width: -3, height: 5) }) == highDynamicRange
          && options(reader { $0.preferredThumbnailSize = CGSize(width: 5, height: -5) }) == highDynamicRange,
          "a size with a side not above zero asks for no thumbnail")
    // A length that is not a number is not zero or below. The limit is the height if it is at
    // least the width, else the width, and counts as nothing when it is not a number.
    let nan = CGFloat.nan
    check(options(reader { $0.preferredThumbnailSize = CGSize(width: nan, height: 5) }) == both(highDynamicRange, thumbnail(0))
          && options(reader { $0.preferredThumbnailSize = CGSize(width: nan, height: nan) }) == both(highDynamicRange, thumbnail(0))
          && options(reader { $0.preferredThumbnailSize = CGSize(width: nan, height: .infinity) }) == both(highDynamicRange, thumbnail(0)),
          "a width that is not a number is a limit of nothing: \(options(reader { $0.preferredThumbnailSize = CGSize(width: nan, height: 5) }))")
    check(options(reader { $0.preferredThumbnailSize = CGSize(width: 5, height: nan) }) == both(highDynamicRange, thumbnail(5))
          && options(reader { $0.preferredThumbnailSize = CGSize(width: 0.5, height: nan) }) == both(highDynamicRange, thumbnail(0)),
          "a height that is not a number leaves the width the limit: \(options(reader { $0.preferredThumbnailSize = CGSize(width: 5, height: nan) }))")
    check(options(reader { $0.preferredThumbnailSize = CGSize(width: nan, height: 0) }) == highDynamicRange
          && options(reader { $0.preferredThumbnailSize = CGSize(width: 0, height: nan) }) == highDynamicRange
          && options(reader { $0.preferredThumbnailSize = CGSize(width: nan, height: -1) }) == highDynamicRange
          && options(reader { $0.preferredThumbnailSize = CGSize(width: -1, height: nan) }) == highDynamicRange,
          "the other side still asks for no thumbnail")
    check(options(reader { $0.prefersHighDynamicRange = false; $0.preferredThumbnailSize = CGSize(width: nan, height: nan) })
          == both(["kCGComputeHDRStats": "true"], thumbnail(0)), "a thumbnail size that is not a number keeps the metadata")
    // The limit is an unsigned count: a length past the largest is the largest.
    check(options(reader { $0.preferredThumbnailSize = CGSize(width: CGFloat.infinity, height: 5) }) == both(highDynamicRange, thumbnail(.max))
          && options(reader { $0.preferredThumbnailSize = CGSize(width: 5, height: 1e300) }) == both(highDynamicRange, thumbnail(.max))
          && options(reader { $0.preferredThumbnailSize = CGSize(width: CGFloat.infinity, height: nan) }) == both(highDynamicRange, thumbnail(.max)),
          "an endless length is the largest limit: \(options(reader { $0.preferredThumbnailSize = CGSize(width: CGFloat.infinity, height: 5) }))")
    check(options(reader { $0.preferredThumbnailSize = CGSize(width: 1e19, height: 5) }) == both(highDynamicRange, thumbnail(10_000_000_000_000_000_000)),
          "a limit may be past the largest signed count")
    check(options(reader { $0.preferredThumbnailSize = CGSize(width: -CGFloat.infinity, height: 5) }) == highDynamicRange, "an endless length below zero asks for no thumbnail")
    func limitType(_ size: CGSize) -> String? {
        ((child(reader { $0.preferredThumbnailSize = size }, "_imageOptions") as? [AnyHashable: Any])?["kCGImageSourceThumbnailMaxPixelSize"] as? NSNumber)
            .map { String(cString: $0.objCType) }
    }
    check(limitType(CGSize(width: nan, height: 5)) == "q" && limitType(CGSize(width: CGFloat.infinity, height: 5)) == "Q",
          "the limit's number is signed until it is too large to be")
    check(options(reader { $0.prefersHighDynamicRange = false; $0.preferredThumbnailSize = CGSize(width: 10, height: 12) })
          == both(["kCGComputeHDRStats": "true"], thumbnail(12)), "a thumbnail without high dynamic range keeps its metadata")
    check(options(reader { $0.prefersHighDynamicRange = false; $0.preparesImagesForDisplay = true; $0.preferredThumbnailSize = CGSize(width: 10.5, height: 12)
                           $0.pixelsPerInch = 72.5 }) == both(both(["kCGComputeHDRStats": "true"], caching), thumbnail(12)), "the options of every setting")
    if let found = child(reader { $0.preferredThumbnailSize = CGSize(width: 10, height: 12) }, "_imageOptions") as? [AnyHashable: Any] {
        check((found["kCGImageSourceThumbnailMaxPixelSize"] as? NSNumber).map { String(cString: $0.objCType) } == "q", "the limit is a whole number")
        check(found["kCGImageSourceDecodeRequestOptions"] is NSDictionary && found["kCGImageSourceDecodeRequest"] is String, "a dictionary and a string")
    } else {
        check(false, "a reader reflects its options")
    }

    // The configuration a reader answers is around the reader's own object, in a new box each
    // time: a write to it changes the reader and every other answer.
    var first = made.configuration
    let second = made.configuration
    check(object(first) === object(made) && object(second) === object(made), "a reader's configuration holds the reader's object")
    check(box(first) !== box(second), "each answer has a box of its own")
    first.pixelsPerInch = 9
    check(object(first) === object(made), "a write to an answer keeps the object")
    check(made.configuration.pixelsPerInch == 9 && second.pixelsPerInch == 9, "a write to an answer changes the reader and its other answers")
    check(given.pixelsPerInch == 2, "but not the configuration the reader was made with")
    let twin = made
    var third = twin.configuration
    third.preparesImagesForDisplay = true
    third.prefersHighDynamicRange = false
    check(made.configuration.preparesImagesForDisplay && !made.configuration.prefersHighDynamicRange, "a copy of a reader shares the object")
    check(options(made) == highDynamicRange && options(twin) == highDynamicRange, "the options stay as they were made")
    // A copy of an answer shares its box, so a write to the copy takes a new object.
    let kept = made.configuration
    var apart = kept
    apart.pixelsPerInch = 3
    check(object(apart) !== object(made) && made.configuration.pixelsPerInch == 9 && kept.pixelsPerInch == 9 && apart.pixelsPerInch == 3,
          "a write to a copy of an answer leaves the reader alone")
    // A write to the configuration a reader was made with does not reach it.
    given.pixelsPerInch = 5
    check(made.configuration.pixelsPerInch == 9, "a write to the given configuration does not reach the reader")

    // The shared reader is one value, changed the same way.
    check(object(UIImageReader.default) === object(UIImageReader.default), "the shared reader keeps one object")
    var shared = UIImageReader.default.configuration
    shared.pixelsPerInch = 11
    check(UIImageReader.default.configuration.pixelsPerInch == 11, "a write changes the shared reader")
    check(UIImageReader(configuration: UIImageReader.Configuration()).configuration.pixelsPerInch == 0, "and no other reader")
    shared.pixelsPerInch = 0
    check(UIImageReader.default.configuration == UIImageReader.Configuration(), "the shared reader is put back")

    // Thumbnails: the larger side of the preferred size limits the image's longer side.
    let data = png(width: 40, height: 20)
    func fitted(_ width: CGFloat, _ height: CGFloat) -> CGSize? { pixels(reader { $0.preferredThumbnailSize = CGSize(width: width, height: height) }, data) }
    let full = CGSize(width: 40, height: 20)
    check(pixels(UIImageReader.default, data) == full, "a reader reads data at full size")
    check(fitted(10, 10) == CGSize(width: 10, height: 5), "a thumbnail keeps the image's shape: \(String(describing: fitted(10, 10)))")
    check(fitted(30, 4) == CGSize(width: 30, height: 15) && fitted(4, 30) == CGSize(width: 30, height: 15),
          "the larger side is the limit, either way round: \(String(describing: fitted(30, 4)))")
    check(fitted(10.5, 3.25) == CGSize(width: 10, height: 5), "the limit loses its fraction")
    check(fitted(100, 100) == full, "an image is not made larger")
    check(fitted(5, 0) == full && fitted(0.25, 0.5) == full, "no thumbnail without a limit")
    check(reader { $0.preferredThumbnailSize = CGSize(width: 10, height: 10) }.image(data: data)?.scale == 1, "a thumbnail has scale 1")
    check(pixels(reader { $0.preferredThumbnailSize = CGSize(width: 10, height: 10) }, Data([1, 2, 3])) == nil, "no thumbnail of bad data")
    check(fitted(5, nan) == CGSize(width: 5, height: 2), "a height that is not a number leaves the width the limit: \(String(describing: fitted(5, nan)))")
    check(fitted(nan, 5) == full && fitted(nan, nan) == full && fitted(0.5, nan) == full, "a width that is not a number limits nothing: \(String(describing: fitted(nan, 5)))")
    check(fitted(nan, 0) == full && fitted(0, nan) == full && fitted(-1, nan) == full, "nor does a size whose other side asks for no thumbnail")
    check(fitted(.infinity, 5) == full && fitted(5, .infinity) == full && fitted(1e300, 5) == full && fitted(1e19, 5) == full && fitted(.infinity, nan) == full,
          "an endless limit gives the full image: \(String(describing: fitted(.infinity, 5)))")

    // A thumbnail size written to a reader's configuration: thumbnails stop when it asks for
    // none, keep the limit the reader was made with when it asks for another, and never start.
    func rewritten(from start: CGSize, to end: CGSize) -> CGSize? {
        let changed = reader { $0.preferredThumbnailSize = start }
        var configuration = changed.configuration
        configuration.preferredThumbnailSize = end
        return pixels(changed, data)
    }
    let ten = CGSize(width: 10, height: 10)
    check(rewritten(from: ten, to: .zero) == full, "a thumbnail size written away gives the full image")
    check(rewritten(from: ten, to: CGSize(width: 5, height: 0)) == full && rewritten(from: ten, to: CGSize(width: 5, height: -5)) == full,
          "as does one with a side not above zero")
    check(rewritten(from: ten, to: CGSize(width: 20, height: 20)) == CGSize(width: 10, height: 5)
          && rewritten(from: ten, to: CGSize(width: 5, height: 5)) == CGSize(width: 10, height: 5), "another size keeps the first limit")
    check(rewritten(from: ten, to: CGSize(width: nan, height: 5)) == CGSize(width: 10, height: 5)
          && rewritten(from: ten, to: CGSize(width: 5, height: nan)) == CGSize(width: 10, height: 5)
          && rewritten(from: ten, to: CGSize(width: nan, height: nan)) == CGSize(width: 10, height: 5)
          && rewritten(from: ten, to: CGSize(width: CGFloat.infinity, height: 5)) == CGSize(width: 10, height: 5),
          "a size that is not a number written later keeps the first limit: \(String(describing: rewritten(from: ten, to: CGSize(width: nan, height: 5))))")
    check(rewritten(from: ten, to: CGSize(width: nan, height: 0)) == full && rewritten(from: ten, to: CGSize(width: -1, height: nan)) == full
          && rewritten(from: ten, to: CGSize(width: -CGFloat.infinity, height: 5)) == full, "unless its other side asks for no thumbnail")
    check(rewritten(from: CGSize(width: nan, height: 5), to: ten) == full, "a reader made with a limit of nothing never makes thumbnails")
    check(rewritten(from: .zero, to: ten) == full, "a size written later starts no thumbnails")
    let cleared = reader { $0.preferredThumbnailSize = ten }
    var clearing = cleared.configuration
    clearing.preferredThumbnailSize = .zero
    check(options(cleared) == both(highDynamicRange, thumbnail(10)) && cleared.configuration.preferredThumbnailSize == .zero,
          "the options keep the limit the configuration no longer has")

    // The Objective-C reader answers a copy of its configuration each time, and fits the same way.
    let plain = __UIImageReaderConfiguration()
    plain.preferredThumbnailSize = CGSize(width: 4, height: 30)
    let objectReader = __UIImageReader(configuration: plain)
    check(objectReader.configuration !== plain && objectReader.configuration !== objectReader.configuration, "the Objective-C reader answers copies")
    objectReader.configuration.preferredThumbnailSize = .zero
    let small: UIImage? = objectReader.image(with: data)
    check(small?.size == CGSize(width: 30, height: 15), "a write to a copy does not reach the Objective-C reader: \(String(describing: small?.size))")
    func objectFitted(_ width: CGFloat, _ height: CGFloat) -> CGSize? {
        let configuration = __UIImageReaderConfiguration()
        configuration.preferredThumbnailSize = CGSize(width: width, height: height)
        let image: UIImage? = __UIImageReader(configuration: configuration).image(with: data)
        return image.map { CGSize(width: $0.size.width * $0.scale, height: $0.size.height * $0.scale) }
    }
    check(objectFitted(5, nan) == CGSize(width: 5, height: 2) && objectFitted(nan, 5) == full && objectFitted(nan, nan) == full
          && objectFitted(nan, 0) == full && objectFitted(.infinity, 5) == full && objectFitted(-.infinity, 5) == full,
          "the Objective-C reader takes sizes that are not numbers the same way: \(String(describing: objectFitted(5, nan)))")

    // A thumbnail is not turned: it has the orientation the image has at full size, and so a
    // size in points with the full image's sides. The eight orientations a file may have, in
    // order, and the orientation an image of each has.
    let orientations: [UIImage.Orientation] = [.up, .upMirrored, .down, .downMirrored, .leftMirrored, .right, .rightMirrored, .left]
    let tenReader = reader { $0.preferredThumbnailSize = ten }
    plain.preferredThumbnailSize = ten
    let tenObjectReader = __UIImageReader(configuration: plain)
    for (index, orientation) in orientations.enumerated() {
        let turned = jpeg(width: 40, height: 20, orientation: index + 1)
        let sideways = index >= 4
        let whole = UIImageReader.default.image(data: turned)
        check(whole?.imageOrientation == orientation && whole?.size == (sideways ? CGSize(width: 20, height: 40) : full),
              "an image of orientation \(index + 1) at full size: \(String(describing: whole?.imageOrientation.rawValue)) \(String(describing: whole?.size))")
        let swiftThumbnail: UIImage? = tenReader.image(data: turned), objectThumbnail: UIImage? = tenObjectReader.image(with: turned)
        for (name, image) in [("thumbnail", swiftThumbnail), ("Objective-C thumbnail", objectThumbnail)] {
            check(image?.imageOrientation == orientation, "a \(name) of orientation \(index + 1) keeps it: \(String(describing: image?.imageOrientation.rawValue))")
            check(image?.cgImage?.width == 10 && image?.cgImage?.height == 5, "a \(name) of orientation \(index + 1) is not turned: \(String(describing: image?.cgImage?.width))")
            check(image?.size == (sideways ? CGSize(width: 5, height: 10) : CGSize(width: 10, height: 5)) && image?.scale == 1,
                  "a \(name) of orientation \(index + 1) has the full image's sides: \(String(describing: image?.size))")
        }
    }
}

func runImageReaderReflectionTests() {
    testReader()
    let boxText = "<ObjCImplWrapper<UIImageReaderConfiguration> impl: <UIImageReaderConfiguration: 0x>>"
    let implText = "UIKit.WrappedObjCImpl<__C.UIImageReaderConfiguration>(wrapper: \(boxText))"

    // One stored field: a value around a box around the Objective-C object.
    var configuration = UIImageReader.Configuration()
    check(labels(configuration) == ["__impl"], "a configuration's reflected fields: \(labels(configuration))")
    check(Mirror(reflecting: configuration).displayStyle == .struct, "a configuration reflects as a struct")
    check(MemoryLayout<UIImageReader.Configuration>.size == 8, "a configuration is one reference wide")
    check(masked(String(describing: configuration)) == "Configuration(__impl: \(implText))", "a configuration prints as the system's: \(configuration)")
    check(masked(String(reflecting: configuration)) == "UIKit.UIImageReader.Configuration(__impl: \(implText))",
          "a configuration's debug text: \(String(reflecting: configuration))")
    var dumped = ""
    dump(configuration, to: &dumped)
    check(masked(dumped) == """
        ▿ UIKit.UIImageReader.Configuration
          ▿ __impl: UIKit.WrappedObjCImpl<__C.UIImageReaderConfiguration>
            ▿ wrapper: \(boxText) #0
              - impl: <UIImageReaderConfiguration: 0x> #1
                - super: NSObject

        """, "a configuration dumps as the system's: \(masked(dumped))")
    if let impl = child(configuration, "__impl"), let wrapper = box(configuration) {
        check(String(describing: type(of: impl)) == "WrappedObjCImpl<UIImageReaderConfiguration>", "the field's type: \(type(of: impl))")
        check(labels(impl) == ["wrapper"] && Mirror(reflecting: impl).displayStyle == .struct, "the field is a struct of one box")
        check(String(reflecting: type(of: wrapper)) == "UIKit.ObjCImplWrapper<__C.UIImageReaderConfiguration>", "the box's type: \(String(reflecting: type(of: wrapper)))")
        check(labels(wrapper) == ["impl"] && Mirror(reflecting: wrapper).displayStyle == .class, "the box is a class holding the object")
        check(!(wrapper is NSObject), "the box is not an Objective-C object")
        check(masked(String(describing: wrapper)) == boxText && masked(String(reflecting: wrapper)) == boxText, "the box describes itself and its object")
    } else {
        check(false, "a configuration reflects a box")
    }
    check(object(configuration).map { NSStringFromClass(type(of: $0)) } == "UIImageReaderConfiguration", "the box holds the Objective-C configuration")

    // The defaults, and the settings read back from the object.
    check(configuration.prefersHighDynamicRange && !configuration.preparesImagesForDisplay && configuration.preferredThumbnailSize == .zero
          && configuration.pixelsPerInch == 0, "the default settings")
    configuration.pixelsPerInch = 72.5
    check(configuration.pixelsPerInch == 72.5 && (object(configuration)?.value(forKey: "pixelsPerInch") as? Double) == 72.5,
          "a setting is kept on the object")
    check(masked(String(describing: configuration)) == "Configuration(__impl: \(implText))", "a changed configuration prints the same way")

    // A copy shares the box; a write to a value whose box is also held elsewhere makes a new box
    // and a new object, and leaves the old ones alone.
    var written = UIImageReader.Configuration()
    let copy = written
    let oldBox = box(written), oldObject = object(written)
    check(box(copy) === oldBox, "a copy shares the box")
    written.pixelsPerInch = 2
    written.preferredThumbnailSize = CGSize(width: 3, height: 4)
    written.prefersHighDynamicRange = false
    written.preparesImagesForDisplay = true
    check(box(written) !== oldBox && object(written) !== oldObject, "a write to a shared value takes a new box and object")
    check((oldObject?.value(forKey: "pixelsPerInch") as? Double) == 0 && (object(written)?.value(forKey: "pixelsPerInch") as? Double) == 2,
          "the old object keeps its settings")
    check(copy.pixelsPerInch == 0 && copy.preferredThumbnailSize == .zero && copy.prefersHighDynamicRange && !copy.preparesImagesForDisplay,
          "the copy is unchanged")
    check(written.pixelsPerInch == 2 && written.preferredThumbnailSize == CGSize(width: 3, height: 4) && !written.prefersHighDynamicRange
          && written.preparesImagesForDisplay, "the written value has every new setting")

    // Equality is by the four settings, not by the object.
    check(copy == UIImageReader.Configuration() && written != copy, "configurations compare by their settings")
    var back = UIImageReader.Configuration()
    back.pixelsPerInch = 5
    back.pixelsPerInch = 0
    check(back == UIImageReader.Configuration(), "a setting put back compares equal")
    var one = UIImageReader.Configuration(), other = UIImageReader.Configuration()
    one.preferredThumbnailSize = CGSize(width: 1, height: 2)
    other.preferredThumbnailSize = CGSize(width: 1, height: 2)
    check(one == other, "separately made configurations with the same settings are equal")
    other.prefersHighDynamicRange = false
    check(one != other, "a different dynamic range preference differs")
    other.prefersHighDynamicRange = true
    other.preparesImagesForDisplay = true
    check(one != other, "a different preparation differs")
    other.preparesImagesForDisplay = false
    other.preferredThumbnailSize = CGSize(width: 1, height: 3)
    check(one != other, "a different thumbnail size differs")

    // A reader takes the settings as they are when it is made.
    let taken = UIImageReader(configuration: written)
    check(taken.configuration == written && taken.configuration.pixelsPerInch == 2, "a reader answers the configuration it was given")
    check(object(taken.configuration) !== object(written), "a reader keeps its own object")
    written.pixelsPerInch = 9
    check(taken.configuration.pixelsPerInch == 2, "a later write does not reach the reader")
    check(labels(taken.configuration) == ["__impl"], "a reader's configuration reflects the same field")
}
