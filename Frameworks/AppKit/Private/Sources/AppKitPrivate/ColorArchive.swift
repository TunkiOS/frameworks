import Foundation

/// The text form of the component lists in a color's keyed archive: numbers
/// separated by spaces, ended by a zero byte.
public enum ColorArchive {
    /// The numbers in the bytes of a list, up to the first zero byte.
    public static func numbers(_ bytes: [UInt8]) -> [Double] {
        String(decoding: bytes.prefix { $0 != 0 }, as: UTF8.self).split(separator: " ").compactMap { Double($0) }
    }

    /// The bytes of a list: the numbers to ten significant digits, then a zero byte.
    public static func bytes(_ values: [Double]) -> [UInt8] {
        Array(values.map { String(format: "%.10g", $0) }.joined(separator: " ").utf8) + [0]
    }

    /// The `NSColorSpace` value an archive gives a color, by the layout of its components.
    public enum Layout: Int {
        /// Calibrated red, green, blue, with alpha if it is not 1.
        case calibratedRGB = 1
        /// Device red, green, blue, with alpha if it is not 1.
        case deviceRGB = 2
        /// Calibrated white, with alpha if it is not 1.
        case calibratedWhite = 3
        /// Device white, with alpha if it is not 1.
        case deviceWhite = 4
        /// Cyan, magenta, yellow, black, with alpha if it is not 1.
        case cmyk = 5
        /// A catalog color by names, with its value under another key.
        case catalog = 6
    }

    /// A list of components with the alpha left off when it is 1.
    public static func trimmed(_ components: [Double], alphaAt index: Int) -> [Double] {
        components.count > index && components[index] == 1 ? Array(components[..<index]) : components
    }
}
