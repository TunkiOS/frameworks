/// The one renderer there is, and what it says of itself.
public enum Renderer {
    /// The number of the renderer of an Apple silicon Mac's graphics processor, on macOS 27.0.
    public static let identifier: Int32 = 0x1027F00
    /// `kCGLRendererGenericFloatID`: the renderer that draws without a graphics processor.
    public static let software: Int32 = 0x20400
    /// The bit of the one display.
    public static let displayMask: Int32 = 1

    /// A property, by its number in `CGLRendererProperty`.
    public static func value(of property: Int32) throws(Failure) -> Int32 {
        switch property {
        case 70: identifier
        case 84: displayMask
        case 53, 75, 140, 141, 142: 0
        case 54, 73, 76, 78, 80, 81, 83, 108, 111, 122, 123, 128, 129, 130: 1
        case 100: 0x1 | 0x4 | 0x8                     // monoscopic; single and double buffers
        case 103: 0x0A84_8000                         // colors of 32 and 64 bits, and floating point ones
        case 104: 0x0800_0000                         // an accumulation buffer of 128 bits
        case 105: 0x1 | 0x1000                        // depth of 0 and 32 bits
        case 106: 0x1 | 0x80                          // stencils of 0 and 8 bits
        case 107: 2
        case 109: 4
        case 110: 0x1 | 0x2                           // supersampling and multisampling
        case 120, 121: 2047 << 20
        case 131, 132: 2048
        case 133: 4
        default: throw .property
        }
    }
}

/// The versions of OpenGL a program can ask for, by the numbers of `CGLOpenGLProfile`.
public enum Profile: Int32, Sendable {
    case legacy = 0x1000, core3 = 0x3200, core4 = 0x4100
}

/// What a program asks of its buffers, as the attributes of `CGLPixelFormatAttribute`, and what it gets.
///
/// Sizes are what macOS 27.0 gives on Apple silicon: 32 bits of color and depth whatever was asked, 8 of stencil.
public struct PixelFormat: Equatable, Sendable {
    public private(set) var profile = Profile.legacy
    public private(set) var isSoftware = false
    private var flags: Set<Int32> = []
    private var sizes: [Int32: Int32] = [:]

    /// The attributes that are followed by a value. 0 ends the list only where an attribute may be.
    public static let takesValue: Set<Int32> = [7, 8, 11, 12, 13, 14, 55, 56, 70, 84, 99, 128]
    private static let known: Set<Int32> = [
        1, 3, 5, 51, 52, 54, 57, 58, 59, 60, 61, 71, 72, 73, 74, 75, 76, 77, 78, 80, 81, 83, 90, 91, 96, 97, 101,
    ]

    /// Takes the attributes from a function that gives one after another.
    public init(next: () -> Int32) throws(Failure) {
        while case let attribute = next(), attribute != 0 {
            if Self.takesValue.contains(attribute) {
                let value = next()
                guard value >= 0 else { throw .value }
                sizes[attribute] = value
            } else {
                guard Self.known.contains(attribute) else { throw .attribute }
                flags.insert(attribute)
            }
        }
        if let asked = sizes[99] {
            guard let profile = Profile(rawValue: asked) else { throw .attribute }
            self.profile = profile
        }
        if sizes[84] == 0 { throw .display }
        if profile != .legacy, has(7) || has(14) { throw .attribute }
        if let renderer = sizes[70], renderer != Renderer.identifier {
            guard renderer == Renderer.software, !flags.contains(73), !flags.contains(97) else { throw .pixelFormat }
            isSoftware = true
        }
        if size(13) > 8 || size(7) > 4 || size(14) > 128 { throw .pixelFormat }
    }

    private func size(_ attribute: Int32) -> Int32 { sizes[attribute] ?? 0 }
    private func has(_ attribute: Int32) -> Bool { size(attribute) > 0 }

    /// The value of an attribute for one of the renderers, of which there is one.
    public func value(of attribute: Int32, screen: Int32) throws(Failure) -> Int32 {
        guard screen == 0 else { throw .value }
        let float = flags.contains(58), isLegacy = profile == .legacy
        let isOn: Bool
        switch attribute {
        case 7: return size(7)
        case 8: return float && size(8) > 32 ? 64 : 32
        case 11: return float && size(8) > 32 ? 16 : 8
        case 12: return has(12) || has(13) ? 32 : 0
        case 13: return has(13) ? 8 : 0
        case 14: return has(14) ? 128 : 0
        case 55: return has(55) ? 1 : 0
        case 56: return !has(55) ? 0 : has(56) ? min(size(56), 4) : 4
        case 70: return isSoftware ? Renderer.software : Renderer.identifier
        case 84: return Renderer.displayMask
        case 99: return profile.rawValue
        case 128: return 1
        case 5: isOn = flags.contains(5) || flags.contains(3)
        case 53, 78, 80, 81, 83: isOn = isLegacy
        case 54, 57, 58, 59, 60, 61, 72: isOn = flags.contains(attribute)
        case 71, 75, 76: isOn = isSoftware || (attribute != 75 && flags.contains(attribute))
        case 73, 97: isOn = !isSoftware
        case 77: isOn = true
        case 90, 91: isOn = isSoftware || flags.contains(90) || flags.contains(91)
        case 96, 101: isOn = isSoftware || flags.contains(96) || flags.contains(101)
        case 1, 3, 6, 51, 52, 74: isOn = false
        default: throw .attribute
        }
        return isOn ? 1 : 0
    }
}
