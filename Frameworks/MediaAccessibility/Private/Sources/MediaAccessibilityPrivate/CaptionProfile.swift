// The styles captions are drawn in. A profile is one named style: each of its values comes with whether the content's own
// style, where it has one, goes before it. The four profiles here are the system's, with the values macOS 27.0 answers for them.

/// One value of a style, and whether content that has a style of its own keeps it.
@frozen public struct CaptionSetting<Value: Sendable & Equatable>: Sendable, Equatable {
    /// The value of the style.
    public var value: Value
    /// Whether the content's own value, if it has one, is used in place of this one.
    public var prefersContent: Bool

    /// A value, and whether the content's own goes before it.
    @inlinable public init(_ value: Value, prefersContent: Bool) {
        self.value = value
        self.prefersContent = prefersContent
    }
}

/// An opaque color in device RGB. How much of it shows is a separate value of the style.
@frozen public struct CaptionColor: Sendable, Equatable {
    /// The red part, from 0 to 1.
    public var red: Double
    /// The green part, from 0 to 1.
    public var green: Double
    /// The blue part, from 0 to 1.
    public var blue: Double

    /// A color from its three parts.
    @inlinable public init(red: Double, green: Double, blue: Double) {
        self.red = red
        self.green = green
        self.blue = blue
    }

    /// White, the color of caption text.
    public static let white = CaptionColor(red: 1, green: 1, blue: 1)
    /// Black, the color behind and around caption text.
    public static let black = CaptionColor(red: 0, green: 0, blue: 0)
}

/// The face a kind of caption font is drawn in.
public struct CaptionFace: Sendable, Equatable {
    /// The PostScript name of the face.
    public var name: String
    /// The system font usage the face also stands for, for the faces that are the system's own.
    public var usage: String?

    /// A face from its name and, for a system face, its usage.
    public init(_ name: String, usage: String? = nil) {
        self.name = name
        self.usage = usage
    }

    /// The system font, which stands in for a kind of font no style knows.
    public static let system = CaptionFace(".AppleSystemUIFont")
    /// The system's monospaced font.
    public static let monospaced = CaptionFace(".AppleSystemUIFontMonospaced-Regular", usage: "CTFontSystemUIMonospacedRegular")
}

/// How the edges of caption text are drawn. The numbers are the public interface's.
public enum CaptionEdge: Int, Sendable {
    /// No edge style was chosen.
    case undefined = 0
    /// Plain text.
    case none = 1
    /// Text that looks raised from the picture.
    case raised = 2
    /// Text that looks pressed into the picture.
    case depressed = 3
    /// An outline of the same width all around.
    case uniform = 4
    /// A shadow below the text.
    case dropShadow = 5
}

/// A named style of captions.
public struct CaptionProfile: Sendable, Equatable {
    /// The number of kinds of caption font: default, two with serifs, two without, casual, cursive and small capitals.
    public static let fontStyleCount = 8

    /// What names the profile.
    public var id: String
    /// The name people see, or nil for a profile nobody defined.
    public var name: String?
    /// The color of the text.
    public var foreground: CaptionSetting<CaptionColor>
    /// The color right behind the text.
    public var background: CaptionSetting<CaptionColor>
    /// The color of the area around all the lines.
    public var window: CaptionSetting<CaptionColor>
    /// How opaque the text is, from 0 to 1.
    public var foregroundOpacity: CaptionSetting<Double>
    /// How opaque the color behind the text is.
    public var backgroundOpacity: CaptionSetting<Double>
    /// How opaque the area around the lines is.
    public var windowOpacity: CaptionSetting<Double>
    /// The radius of that area's corners, in points.
    public var cornerRadius: CaptionSetting<Double>
    /// The size of the text, as a multiple of the size the content asks for.
    public var relativeSize: CaptionSetting<Double>
    /// How the edges of the text are drawn.
    public var edge: CaptionSetting<CaptionEdge>
    /// The face of each kind of font, in the order of the public interface.
    public var faces: [CaptionFace]
    /// Whether content that names its own fonts keeps them.
    public var facesPreferContent: Bool
    /// The width of the outline of the text; 0 is none.
    public var strokeWidth: Int
    /// Whether the style counts as one somebody changed.
    public var isCustomized: Bool

    /// The face and outline width of a kind of font, and whether the content's own font goes first.
    ///
    /// A kind outside the eight is the system font, which content never replaces.
    public func font(style: Int) -> (face: CaptionFace, strokeWidth: Int, prefersContent: Bool) {
        guard faces.indices.contains(style) else { return (.system, strokeWidth, false) }
        return (faces[style], strokeWidth, facesPreferContent)
    }

    /// The same style with every value used as it is, which is how the system's own defaults are answered.
    public var withoutContentPreference: CaptionProfile {
        var copy = self
        copy.foreground.prefersContent = false
        copy.background.prefersContent = false
        copy.window.prefersContent = false
        copy.foregroundOpacity.prefersContent = false
        copy.backgroundOpacity.prefersContent = false
        copy.windowOpacity.prefersContent = false
        copy.cornerRadius.prefersContent = false
        copy.relativeSize.prefersContent = false
        copy.edge.prefersContent = false
        copy.facesPreferContent = false
        return copy
    }
}

extension CaptionProfile {
    /// The faces of the eight kinds of font when a style doesn't change them.
    static let standardFaces: [CaptionFace] = [
        CaptionFace(".AppleSystemUIFontMedium"), .monospaced, CaptionFace("IowanOldStyle-Bold"), CaptionFace("Menlo-Bold"),
        CaptionFace("TrebuchetMS-Bold"), CaptionFace("AvenirNext-Medium"), CaptionFace(".SavoyeLetPlainCC"),
        CaptionFace("Copperplate-Bold"),
    ]

    /// The identifier of the style a system starts with.
    public static let defaultID = "MACaptionProfile-Default"

    /// White text on a half transparent rounded area: the style a system starts with.
    public static let transparentBackground = CaptionProfile(
        id: defaultID, name: "Transparent Background",
        foreground: .init(.white, prefersContent: true), background: .init(.black, prefersContent: false),
        window: .init(.black, prefersContent: true), foregroundOpacity: .init(1, prefersContent: true),
        backgroundOpacity: .init(0, prefersContent: false), windowOpacity: .init(0.5, prefersContent: false),
        cornerRadius: .init(8, prefersContent: false), relativeSize: .init(1, prefersContent: true),
        edge: .init(.none, prefersContent: true), faces: standardFaces, facesPreferContent: true, strokeWidth: 0,
        isCustomized: false)

    /// Monospaced white text on black boxes, as captions of old television sets looked.
    public static let classic = CaptionProfile(
        id: "MACaptionProfile-Classic", name: "Classic",
        foreground: .init(.white, prefersContent: true), background: .init(.black, prefersContent: true),
        window: .init(.black, prefersContent: true), foregroundOpacity: .init(1, prefersContent: true),
        backgroundOpacity: .init(1, prefersContent: true), windowOpacity: .init(0, prefersContent: false),
        cornerRadius: .init(0, prefersContent: false), relativeSize: .init(1, prefersContent: true),
        edge: .init(.none, prefersContent: true), faces: Array(repeating: .monospaced, count: fontStyleCount),
        facesPreferContent: true, strokeWidth: 0, isCustomized: false)

    /// The starting style with text half as large again, at that size whatever the content asks for.
    public static let largeText = CaptionProfile(
        id: "MACaptionProfile-LargeText", name: "Large Text",
        foreground: .init(.white, prefersContent: true), background: .init(.black, prefersContent: false),
        window: .init(.black, prefersContent: true), foregroundOpacity: .init(1, prefersContent: true),
        backgroundOpacity: .init(0, prefersContent: false), windowOpacity: .init(0.5, prefersContent: false),
        cornerRadius: .init(10, prefersContent: false), relativeSize: .init(1.5, prefersContent: false),
        edge: .init(.none, prefersContent: true), faces: [.system] + standardFaces.dropFirst(), facesPreferContent: true,
        strokeWidth: 0, isCustomized: false)

    /// Large outlined text with nothing behind it.
    public static let outlineText = CaptionProfile(
        id: "MACaptionProfile-OutlineText", name: "Outline Text",
        foreground: .init(.white, prefersContent: true), background: .init(.black, prefersContent: false),
        window: .init(.black, prefersContent: true), foregroundOpacity: .init(1, prefersContent: true),
        backgroundOpacity: .init(0, prefersContent: false), windowOpacity: .init(0, prefersContent: false),
        cornerRadius: .init(10, prefersContent: false), relativeSize: .init(1.5, prefersContent: true),
        edge: .init(.uniform, prefersContent: true), faces: [.system] + standardFaces.dropFirst(), facesPreferContent: true,
        strokeWidth: 3, isCustomized: false)

    /// The system's profiles, in the order they are listed.
    public static let builtIn: [CaptionProfile] = [classic, largeText, outlineText, transparentBackground]

    /// The style behind an identifier no profile has.
    ///
    /// QUIRK: an unknown profile is not the default one. Inside MACaptionAppearanceExecuteBlockForProfileID with an
    /// identifier nobody defined, macOS 27.0 answers opaque black behind and around white text, square corners, an
    /// undefined edge style, every value to be used as it is, and that the style is customized. Seen by reading each
    /// value in such a block; pinned by `unknownProfile` in the private tests and by Tests/main.m.
    public static func undefined(id: String) -> CaptionProfile {
        CaptionProfile(
            id: id, name: nil,
            foreground: .init(.white, prefersContent: false), background: .init(.black, prefersContent: false),
            window: .init(.black, prefersContent: false), foregroundOpacity: .init(1, prefersContent: false),
            backgroundOpacity: .init(1, prefersContent: false), windowOpacity: .init(1, prefersContent: false),
            cornerRadius: .init(0, prefersContent: false), relativeSize: .init(1, prefersContent: false),
            edge: .init(.undefined, prefersContent: false), faces: standardFaces, facesPreferContent: false, strokeWidth: 0,
            isCustomized: true)
    }

    /// The profile an identifier names: one of the system's, or the bare style of an unknown one.
    public static func named(_ id: String) -> CaptionProfile {
        builtIn.first { $0.id == id } ?? undefined(id: id)
    }
}
