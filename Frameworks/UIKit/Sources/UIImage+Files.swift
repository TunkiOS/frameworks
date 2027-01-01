import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers
import UIKitPrivate

// UIImage and files: decoding with Image I/O, encoding to PNG and JPEG, the
// bundle lookup behind imageNamed:, and stand-ins for system symbols.

/// Reading and writing image files through Image I/O.
enum ImageFiles {
    /// The decoded first frame of data and its orientation, if it is an image.
    static func decode(_ data: Data) -> (CGImage, UIImage.Orientation)? {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              CGImageSourceGetCount(source) > 0,
              let image = CGImageSourceCreateImageAtIndex(source, 0, nil) else { return nil }
        let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any]
        let exif = (properties?[kCGImagePropertyOrientation] as? NSNumber)?.uint32Value ?? 1
        return (image, orientation(exif: exif))
    }

    /// The UIKit orientation of an EXIF orientation (1 to 8).
    static func orientation(exif: UInt32) -> UIImage.Orientation {
        switch exif {
        case 2: return .upMirrored
        case 3: return .down
        case 4: return .downMirrored
        case 5: return .leftMirrored
        case 6: return .right
        case 7: return .rightMirrored
        case 8: return .left
        default: return .up
        }
    }

    /// The EXIF orientation of a UIKit orientation.
    static func exif(_ orientation: UIImage.Orientation) -> UInt32 {
        switch orientation {
        case .up: return 1
        case .upMirrored: return 2
        case .down: return 3
        case .downMirrored: return 4
        case .leftMirrored: return 5
        case .right: return 6
        case .rightMirrored: return 7
        case .left: return 8
        @unknown default: return 1
        }
    }

    /// An image encoded in a format, with its orientation recorded.
    static func encode(_ image: UIImage, type: UTType, quality: CGFloat?) -> Data? {
        guard let cgImage = image.cgImage else { return nil }
        let data = NSMutableData()
        guard let destination = CGImageDestinationCreateWithData(data as CFMutableData, type.identifier as CFString, 1, nil) else { return nil }
        var properties: [CFString: Any] = [kCGImagePropertyOrientation: exif(image.imageOrientation)]
        if let quality { properties[kCGImageDestinationLossyCompressionQuality] = min(max(quality, 0), 1) }
        CGImageDestinationAddImage(destination, cgImage, properties as CFDictionary)
        guard CGImageDestinationFinalize(destination) else { return nil }
        return data as Data
    }

    /// The image file of a name in a bundle, the best one for the traits'
    /// scale and idiom (the main screen's when there are none).
    static func named(_ name: String, in bundle: Bundle, traits: UITraitCollection?) -> UIImage? {
        let screen = UIScreen.main
        let traitScale = traits?.displayScale ?? 0
        let scale = Int((traitScale > 0 ? traitScale : screen.scale).rounded())
        let idiom = traits.map { $0.userInterfaceIdiom } ?? UIDevice.current.userInterfaceIdiom
        let suffix: String? = idiom == .pad ? "ipad" : idiom == .phone ? "iphone" : nil
        guard let resources = bundle.resourceURL else { return nil }
        for candidate in ImageFileLookup.candidates(for: name, screenScale: scale, idiomSuffix: suffix) {
            let url = resources.appendingPathComponent(candidate.file)
            guard let data = try? Data(contentsOf: url), let (cgImage, orientation) = decode(data) else { continue }
            let found = UIImage(cgImage: cgImage, scale: CGFloat(candidate.scale), orientation: orientation)
            found.record.fileName = name
            return found
        }
        return nil
    }

    /// Images standing for system symbols, by name.
    private static let lock = NSLock()
    nonisolated(unsafe) private static var symbols: [String: UIImage] = [:]

    static func symbol(_ name: String) -> UIImage? {
        lock.lock(); defer { lock.unlock() }
        return symbols[name]
    }

    static func setSymbol(_ image: UIImage?, for name: String) {
        lock.lock(); defer { lock.unlock() }
        symbols[name] = image
    }
}

@objc(UIImageFiles) @implementation
extension UIImage {
    @objc(imageNamed:inBundle:compatibleWithTraitCollection:) class func image(named name: String, in bundle: Bundle?, compatibleWith traitCollection: UITraitCollection?) -> UIImage? { UIImage(named: name, in: bundle, compatibleWith: traitCollection) }

    @objc(imageWithContentsOfFile:) class func image(contentsOfFile path: String) -> UIImage? {
        UIImage(contentsOfFile: path)
    }

    @objc(initWithContentsOfFile:) convenience init?(contentsOfFile path: String) {
        guard let data = FileManager.default.contents(atPath: path), let (cgImage, orientation) = ImageFiles.decode(data) else { return nil }
        let scale = ImageFileLookup.scale(ofFile: (path as NSString).lastPathComponent)
        self.init(cgImage: cgImage, scale: CGFloat(scale), orientation: orientation)
    }

    @objc(imageWithData:) class func image(data: Data) -> UIImage? { UIImage(data: data, scale: 1) }

    @objc(imageWithData:scale:) class func image(data: Data, scale: CGFloat) -> UIImage? { UIImage(data: data, scale: scale) }

    @objc(initWithData:) convenience init?(data: Data) { self.init(data: data, scale: 1) }

    @objc(initWithData:scale:) convenience init?(data: Data, scale: CGFloat) {
        guard let (cgImage, orientation) = ImageFiles.decode(data) else { return nil }
        self.init(cgImage: cgImage, scale: scale, orientation: orientation)
    }

    @objc func _compatPNGData() -> Data? { ImageFiles.encode(self, type: .png, quality: nil) }

    @objc(_compatJPEGDataWithCompressionQuality:) func _compatJPEGData(withCompressionQuality compressionQuality: CGFloat) -> Data? {
        ImageFiles.encode(self, type: .jpeg, quality: compressionQuality)
    }

    @objc(systemImageNamed:) class func image(systemName name: String) -> UIImage? {
        ImageFiles.symbol(name) ?? SymbolImages.image(named: name, configuration: nil)
    }

    @objc(_compatRegisterSystemImage:named:) class func _compatRegisterSystemImage(_ image: UIImage?, named name: String) {
        ImageFiles.setSymbol(image, for: name)
    }
}

extension UIImage {
    /// The Swift initializer for the class method `+imageNamed`.
    public convenience init?(named name: String, in bundle: Bundle?, compatibleWith traitCollection: UITraitCollection?) {
        guard let found = ImageFiles.named(name, in: bundle ?? .main, traits: traitCollection) else { return nil }
        self.init()
        record.take(from: found.record)
    }

    /// The Swift initializer for the class method `+systemImageNamed`: an
    /// image registered for the name, or else the symbol's drawing.
    public convenience init?(systemName name: String) {
        guard let found = UIImage.image(systemName: name) else { return nil }
        self.init()
        record.take(from: found.record)
    }

    /// The Swift initializer for the class method `+systemImageNamed:withConfiguration:`.
    public convenience init?(systemName name: String, withConfiguration configuration: UIImage.Configuration?) {
        guard let found = UIImage.image(systemName: name, withConfiguration: configuration) else { return nil }
        self.init()
        record.take(from: found.record)
    }

    /// The Swift initializer for the class method `+systemImageNamed:compatibleWithTraitCollection:`.
    public convenience init?(systemName name: String, compatibleWith traitCollection: UITraitCollection?) {
        guard let found = UIImage.image(systemName: name, compatibleWith: traitCollection) else { return nil }
        self.init()
        record.take(from: found.record)
    }
}
