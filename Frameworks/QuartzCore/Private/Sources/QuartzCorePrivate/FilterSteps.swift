import CoreGraphics
import Foundation

// What a filter's name and inputs come to when it is drawn.

extension FilterState {
    /// The standard deviation of the filter's blur, in points; 0 for a filter that does not blur.
    public var blurRadius: Double {
        name == "gaussianBlur" ? max(number("inputRadius") ?? 0, 0) : 0
    }

    /// Whether the blur keeps its strength at the edges of the layer, where there is nothing more to take in.
    public var keepsEdges: Bool { number("inputNormalizeEdges") == 1 || number("inputHardEdges") == 1 }

    /// The change of color the filter makes, for the ones that are a matrix.
    public var colorMatrix: ColorMatrix? {
        switch name {
        case "colorSaturate": return .saturate(number("inputAmount") ?? 1)
        case "colorBrightness": return .brightness(number("inputAmount") ?? 0)
        case "colorContrast": return .contrast(number("inputAmount") ?? 1)
        case "colorHueRotate": return .hueRotate(number("inputAngle") ?? 0)
        case "colorInvert": return .invert
        case "colorMatrix": return matrix("inputColorMatrix")
        default: return nil
        }
    }

    /// How the filter lets a layer's content show what is behind it.
    public var vibrancy: Vibrancy? {
        switch name {
        case "vibrantColorMatrix": return matrix("inputColorMatrix").map(Vibrancy.matrix)
        case "vibrantDark": return .dark(color("inputColor0"), color("inputColor1"))
        case "vibrantLight": return .light(color("inputColor0"), color("inputColor1"))
        default: return nil
        }
    }

    /// Whether the filter changes anything that is drawn.
    public var isDrawn: Bool { blurRadius > 0 || colorMatrix != nil || vibrancy != nil }

    /// An input that is a matrix: twenty floats in a value or in data.
    private func matrix(_ key: String) -> ColorMatrix? {
        var numbers = [Float](repeating: 0, count: 20)
        let size = numbers.count * MemoryLayout<Float>.size
        if let data = inputs[key] as? Data, data.count == size {
            _ = numbers.withUnsafeMutableBytes { data.copyBytes(to: $0) }
        } else if let value = inputs[key] as? NSValue, !(value is NSNumber) {
            var held = 0
            NSGetSizeAndAlignment(value.objCType, &held, nil)
            guard held == size else { return nil }
            numbers.withUnsafeMutableBytes { value.getValue($0.baseAddress!, size: size) }
        } else {
            return nil
        }
        return ColorMatrix(numbers.map(Double.init))
    }

    /// An input that is a color, in sRGB; clear when it is not set.
    private func color(_ key: String) -> PixelColor {
        guard let value = inputs[key], CFGetTypeID(value as CFTypeRef) == CGColor.typeID, let space = CGColorSpace(name: CGColorSpace.sRGB),
              let color = (value as! CGColor).converted(to: space, intent: .defaultIntent, options: nil),
              let parts = color.components, parts.count == 4 else { return PixelColor(0, 0, 0, 0) }
        return PixelColor(Double(parts[0]), Double(parts[1]), Double(parts[2]), Double(parts[3]))
    }
}

/// The names of the filters that lay a layer over what is behind it.
public enum CompositingNames {
    private static let modes: [String: CGBlendMode] = [
        "multiply": .multiply, "screen": .screen, "overlay": .overlay, "darken": .darken, "lighten": .lighten,
        "colorDodge": .colorDodge, "colorBurn": .colorBurn, "softLight": .softLight, "hardLight": .hardLight,
        "difference": .difference, "exclusion": .exclusion, "hue": .hue, "saturation": .saturation, "color": .color,
        "luminosity": .luminosity, "plusL": .plusLighter, "plusD": .plusDarker, "copy": .copy, "clear": .clear, "xor": .xor,
        "sourceIn": .sourceIn, "sourceOut": .sourceOut, "sourceAtop": .sourceAtop, "destOver": .destinationOver,
        "destIn": .destinationIn, "destOut": .destinationOut, "destAtop": .destinationAtop,
    ]

    /// The blend mode of a filter's name, "multiplyBlendMode" or Core Image's "CIMultiplyBlendMode" say; normal for
    /// a name that is not known.
    public static func mode(_ name: String) -> CGBlendMode {
        var name = name
        if name.hasPrefix("CI") {
            name.removeFirst(2)
            name = name.prefix(1).lowercased() + name.dropFirst()
        }
        for ending in ["BlendMode", "Compositing"] where name.hasSuffix(ending) { name.removeLast(ending.count) }
        return modes[name] ?? .normal
    }
}
