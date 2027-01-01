/// Where `imageNamed:` looks for an image file among a bundle's resources.
public enum ImageFileLookup {
    /// The extensions tried for a name that has none, in order.
    public static let extensions = ["png", "jpg", "jpeg", "gif", "tiff", "tif", "heic", "bmp", "ico"]

    /// The file names to try for an image name, best first, with the scale
    /// each stands for. A name with an extension keeps it; one without tries
    /// each known extension. For each, the device-specific (`~ipad` or
    /// `~iphone`) form of each scale suffix comes before the plain one, and
    /// the screen's scale before the smaller ones, then the unscaled file.
    public static func candidates(for name: String, screenScale: Int, idiomSuffix: String?) -> [(file: String, scale: Int)] {
        let (stem, given) = split(name)
        // A scale written in the name (`icon@2x`) is that scale's only file.
        if let at = stem.range(of: "@", options: .backwards), stem[at.upperBound...].hasSuffix("x"),
           let written = Int(stem[at.upperBound...].dropLast()) {
            return (given.map { [$0] } ?? extensions).map { (stem + "." + $0, written) }
        }
        var scales = Array(stride(from: max(screenScale, 1), through: 2, by: -1))
        scales.append(1)
        var list: [(String, Int)] = []
        for ext in given.map({ [$0] }) ?? extensions {
            for scale in scales {
                let suffix = scale == 1 ? "" : "@\(scale)x"
                if let idiom = idiomSuffix { list.append(("\(stem)\(suffix)~\(idiom).\(ext)", scale)) }
                list.append(("\(stem)\(suffix).\(ext)", scale))
            }
        }
        return list
    }

    /// A file name's stem and extension, when the extension is an image's.
    static func split(_ name: String) -> (String, String?) {
        guard let dot = name.range(of: ".", options: .backwards) else { return (name, nil) }
        let ext = String(name[dot.upperBound...])
        guard extensions.contains(ext.lowercased()) else { return (name, nil) }
        return (String(name[..<dot.lowerBound]), ext)
    }

    /// The scale a file's name says it is drawn at (`@2x`), else 1.
    public static func scale(ofFile file: String) -> Int {
        var stem = split(file).0
        if let tilde = stem.range(of: "~", options: .backwards) { stem = String(stem[..<tilde.lowerBound]) }
        guard let at = stem.range(of: "@", options: .backwards), stem.hasSuffix("x"),
              let value = Int(stem[at.upperBound...].dropLast()), value > 0 else { return 1 }
        return value
    }
}

/// What a symbol image configuration sets, with the values of
/// `UIImageSymbolConfiguration`. A value of 0 (or nil) is one the
/// configuration leaves unset, so that laying one configuration over another
/// keeps the other's value there.
public struct SymbolConfigurationValues: Hashable {
    /// The point size; 0 when unset.
    public var pointSize: Double = 0
    /// `UIImageSymbolWeight`: ultra light 1 to black 9; 0 when unset.
    public var weight = 0
    /// `UIImageSymbolScale`: small 1, medium 2, large 3; -1 is the default
    /// scale, 0 unset.
    public var scale = 0
    /// The text style whose size is taken, in place of a point size.
    public var textStyle: String?
    /// How the symbol's layers are colored, if the configuration says.
    public var coloring: SymbolColoring?
    /// How a variable value shows (0 automatic, 1 color, 2 draw).
    public var variableValueMode = 0
    /// How colors fill the symbol (0 automatic, 1 flat, 2 gradient).
    public var colorRenderingMode = 0
    /// A configuration that sets nothing.
    public init() {}

    /// Whether any value is set.
    public var isEmpty: Bool { self == SymbolConfigurationValues() }

    /// These values with what `other` sets laid over them. A text style and a
    /// point size replace each other; the scale, weight and colors each
    /// replace their own, and so does the coloring.
    public func applying(_ other: SymbolConfigurationValues) -> SymbolConfigurationValues {
        var made = self
        if other.textStyle != nil || other.pointSize != 0 {
            made.textStyle = other.textStyle
            made.pointSize = other.pointSize
        }
        if other.weight != 0 { made.weight = other.weight }
        if other.scale != 0 { made.scale = other.scale }
        if let coloring = other.coloring { made.coloring = coloring }
        if other.variableValueMode != 0 { made.variableValueMode = other.variableValueMode }
        if other.colorRenderingMode != 0 { made.colorRenderingMode = other.colorRenderingMode }
        return made
    }

    /// The configuration without what `other` sets.
    public func removing(_ other: SymbolConfigurationValues) -> SymbolConfigurationValues {
        var made = self
        if other.textStyle != nil || other.pointSize != 0 { made.textStyle = nil; made.pointSize = 0 }
        if other.weight != 0 { made.weight = 0 }
        if other.scale != 0 { made.scale = 0 }
        if other.coloring != nil { made.coloring = nil }
        if other.variableValueMode != 0 { made.variableValueMode = 0 }
        if other.colorRenderingMode != 0 { made.colorRenderingMode = 0 }
        return made
    }

    /// Whether every value `other` sets is set the same here.
    public func contains(_ other: SymbolConfigurationValues) -> Bool {
        applying(other) == self
    }
}

/// The words a symbol configuration is described by.
public enum SymbolConfigurationDescription {
    static let weights = ["", "Ultra Light", "Thin", "Light", "Regular", "Medium", "Semibold", "Bold", "Heavy", "Black"]
    static let scales = [-1: "Default", 1: "Small", 2: "Medium", 3: "Large"]

    /// Each value set as a name and what it is, in the order they are printed; `color` prints a color.
    public static func parts(of values: SymbolConfigurationValues, color: (AnyHashable) -> String) -> [String] {
        var parts: [String] = []
        if let style = values.textStyle { parts.append("textStyle=\(style)") }
        if values.pointSize != 0 { parts.append("pointSize=\(String(format: "%g", values.pointSize))") }
        if values.weight != 0 { parts.append("weight=\(weights.indices.contains(values.weight) ? weights[values.weight] : "\(values.weight)")") }
        if values.scale != 0 { parts.append("scale=\(scales[values.scale] ?? "\(values.scale)")") }
        switch values.coloring {
        case nil: break
        case .monochrome: parts.append("prefers monochrome")
        case .multicolor: parts.append("prefers multicolor")
        case .hierarchical(let one): parts.append("hierarchical color (\(color(one)))")
        case .palette(let all): parts.append("palette colors (\(all.map(color).joined(separator: ",")))")
        }
        if values.variableValueMode != 0 { parts.append("variableValueMode=\(values.variableValueMode == 1 ? "Color" : "Draw")") }
        if values.colorRenderingMode != 0 { parts.append("colorRenderingMode=\(values.colorRenderingMode == 1 ? "Flat" : "Gradient")") }
        return parts
    }
}

/// How a symbol's layers are colored.
public enum SymbolColoring: Hashable {
    /// All in one color.
    case monochrome
    /// In the symbol's own colors.
    case multicolor
    /// In shades of one color, given as the caller's object.
    case hierarchical(AnyHashable)
    /// In the colors given, layer by layer.
    case palette([AnyHashable])
}
