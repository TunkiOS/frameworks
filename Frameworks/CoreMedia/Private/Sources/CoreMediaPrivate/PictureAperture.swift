import Foundation

/// The part of a coded picture that is to be seen, and the shape of its pixels.
public struct PictureAperture: Equatable, Sendable {
    public var width: Double
    public var height: Double
    /// The visible part's size, and how far its middle is from that of the picture.
    public var clean: (width: Double, height: Double, across: Double, down: Double)?
    public var pixelAspect: (horizontal: Double, vertical: Double)?

    public init(width: Double, height: Double, clean: (width: Double, height: Double, across: Double, down: Double)? = nil,
                pixelAspect: (horizontal: Double, vertical: Double)? = nil) {
        (self.width, self.height, self.clean, self.pixelAspect) = (width, height, clean, pixelAspect)
    }

    public static func == (first: Self, second: Self) -> Bool { "\(first)" == "\(second)" }

    /// Where the visible part is. An offset below 0 is towards the top.
    public func rect(fromTop: Bool) -> (x: Double, y: Double, width: Double, height: Double) {
        guard let clean else { return (0, 0, width, height) }
        return ((width - clean.width) / 2 + clean.across, (height - clean.height) / 2 + (fromTop ? clean.down : -clean.down), clean.width, clean.height)
    }

    /// The size to show the picture with, whose height is never changed for the shape of the pixels.
    public func size(usesPixelAspect: Bool, usesClean: Bool) -> (width: Double, height: Double) {
        var size = usesClean ? clean.map { ($0.width, $0.height) } ?? (width, height) : (width, height)
        if usesPixelAspect, let pixelAspect, pixelAspect.horizontal > 0, pixelAspect.vertical > 0 { size.0 *= pixelAspect.horizontal / pixelAspect.vertical }
        return size
    }
}

/// The number under which a file knows a basic type of metadata, as the QuickTime file format lists them.
public func metadataTypeCode(of name: String) -> UInt32? {
    let start = "com.apple.metadata."
    guard name.hasPrefix(start) else { return nil }
    return metadataTypeCodes[String(name.dropFirst(start.count)).replacingOccurrences(of: "datatype.", with: "")]
}

private let metadataTypeCodes: [String: UInt32] = [
    "raw-data": 0, "UTF-8": 1, "UTF-16": 2, "GIF": 12, "JPEG": 13, "PNG": 14, "BMP": 27, "float32": 23, "float64": 24,
    "int8": 65, "int16": 66, "int32": 67, "int64": 74, "uint8": 75, "uint16": 76, "uint32": 77, "uint64": 78,
    "point-float32": 70, "dimensions-float32": 71, "rectangle-float32": 72, "affine-transform-float64": 79, "polygon-float32": 80,
    "polyline-float32": 81, "JSON": 82, "perspective-transform-float64": 83, "raster-rectangle-value": 84,
    "extended-raster-rectangle-value": 85, "video-atlas-layout-value": 86,
]
