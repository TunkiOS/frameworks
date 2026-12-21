// The font families the font manager knows, and its rules for moving between
// their faces: adding and removing bold and italic, stepping the weight, and
// picking a face by traits and weight. The members, weights and trait bits are
// what the system's NSFontManager reports for these families (macOS 27.0.1).

/// One face of a family: an upright font and, where the family has one, its slanted companion.
public struct FontFace: Equatable, Sendable {
    /// The upright font's PostScript name.
    public let upright: String
    /// The upright font's style name, such as "Bold".
    public let uprightStyle: String
    /// The slanted font's PostScript name, if there is one.
    public let slanted: String?
    /// The slanted font's style name.
    public let slantedStyle: String?
    /// The weight on the font manager's scale of 0 to 15, 5 being regular and 9 bold.
    public let weight: Int
    /// The trait bits of the upright font; the slanted one adds the italic bit.
    public let traits: UInt

    public init(_ upright: String, _ uprightStyle: String, _ slanted: String?, _ slantedStyle: String?, weight: Int, traits: UInt = 0) {
        (self.upright, self.uprightStyle, self.slanted, self.slantedStyle) = (upright, uprightStyle, slanted, slantedStyle)
        (self.weight, self.traits) = (weight, traits)
    }
}

/// A member of a family as the font manager lists it.
public struct FontMember: Equatable, Sendable {
    /// The PostScript name.
    public let name: String
    /// The style name.
    public let style: String
    /// The weight.
    public let weight: Int
    /// The trait bits.
    public let traits: UInt
}

/// A family and its faces, lightest first within each group as the system lists them.
public struct FontFamily: Sendable {
    /// The family name.
    public let name: String
    /// The faces.
    public let faces: [FontFace]
    /// The weight of the face bold gives, when it is not the lightest bold face.
    let boldWeight: Int?

    /// The members in the order the font manager lists them: each face upright, then slanted.
    public var members: [FontMember] {
        faces.flatMap { face -> [FontMember] in
            var list = [FontMember(name: face.upright, style: face.uprightStyle, weight: face.weight, traits: face.traits)]
            if let slanted = face.slanted, let style = face.slantedStyle {
                list.append(FontMember(name: slanted, style: style, weight: face.weight, traits: face.traits | FontFamilies.italic))
            }
            return list
        }
    }
}

public enum FontFamilies {
    /// The italic trait bit.
    public static let italic: UInt = 0x1
    /// The bold trait bit.
    public static let bold: UInt = 0x2
    /// The bit that asks for bold to be taken off.
    public static let unbold: UInt = 0x4
    /// The fixed-pitch trait bit.
    public static let fixedPitch: UInt = 0x400
    /// The bit that asks for italic to be taken off.
    public static let unitalic: UInt = 0x100_0000

    private static let system: FontFamily = {
        let weights: [(String, String, Int, UInt)] = [
            ("", "Regular", 5, 0), ("UltraLight", "UltraLight", 2, 0), ("Thin", "Thin", 3, 0x10000), ("Light", "Light", 3, 0),
            ("Medium", "Medium", 6, 0), ("Demi", "Semibold", 8, bold), ("Bold", "Bold", 9, bold), ("Heavy", "Heavy", 10, bold),
            ("Black", "Black", 11, bold),
        ]
        let faces = weights.map { suffix, style, weight, traits in
            FontFace(".AppleSystemUIFont" + suffix, style, ".AppleSystemUIFont" + suffix + "Italic", style + " Italic", weight: weight, traits: traits)
        }
        return FontFamily(name: ".AppleSystemUIFont", faces: faces, boldWeight: 9)
    }()

    private static let monospaced: FontFamily = {
        let weights: [(String, Int, UInt)] = [("Light", 3, 0), ("Regular", 5, 0), ("Medium", 6, 0), ("Semibold", 8, bold), ("Bold", 9, bold), ("Heavy", 10, bold)]
        let faces = weights.map { style, weight, traits in
            FontFace(".AppleSystemUIFontMonospaced-" + style, style, nil, nil, weight: weight, traits: traits | fixedPitch | 0x4000)
        }
        return FontFamily(name: ".AppleSystemUIFontMonospaced", faces: faces, boldWeight: nil)
    }()

    /// Every family, in the order the font manager lists them.
    public static let all: [FontFamily] = [
        FontFamily(name: "Helvetica", faces: [
            FontFace("Helvetica", "Regular", "Helvetica-Oblique", "Oblique", weight: 5),
            FontFace("Helvetica-Light", "Light", "Helvetica-LightOblique", "Light Oblique", weight: 3),
            FontFace("Helvetica-Bold", "Bold", "Helvetica-BoldOblique", "Bold Oblique", weight: 9, traits: bold),
        ], boldWeight: nil),
        FontFamily(name: "Menlo", faces: [
            FontFace("Menlo-Regular", "Regular", "Menlo-Italic", "Italic", weight: 5, traits: fixedPitch),
            FontFace("Menlo-Bold", "Bold", "Menlo-BoldItalic", "Bold Italic", weight: 9, traits: fixedPitch | bold),
        ], boldWeight: nil),
        system,
        monospaced,
    ]

    /// The family of the name, in any case.
    public static func family(named name: String) -> FontFamily? {
        all.first { $0.name.lowercased() == name.lowercased() }
    }

    /// The family, face and slant of a font name.
    public static func locate(_ name: String) -> (family: FontFamily, face: FontFace, slanted: Bool)? {
        for family in all {
            for face in family.faces {
                if face.upright == name { return (family, face, false) }
                if face.slanted == name { return (family, face, true) }
            }
        }
        return nil
    }

    /// The member a font name is.
    public static func member(named name: String) -> FontMember? {
        guard let (family, _, _) = locate(name) else { return nil }
        return family.members.first { $0.name == name }
    }

    private static func name(of face: FontFace, slanted: Bool) -> String {
        slanted ? face.slanted ?? face.upright : face.upright
    }

    /// The font a name becomes with traits added: bold, italic, or (when asked) without them; taking a trait off wins over adding it. A name the families do not hold, or a trait they cannot give, stays as it is.
    public static func adding(_ traits: UInt, to name: String) -> String {
        guard let (family, face, slanted) = locate(name) else { return name }
        var target = face
        var slant = slanted
        if traits & unbold != 0 {
            if face.traits & bold != 0 { target = nearest(in: family.faces.filter { $0.traits & bold == 0 }, to: 5) ?? face }
        } else if traits & bold != 0, face.traits & bold == 0 {
            let bolds = family.faces.filter { $0.traits & bold != 0 }
            target = family.boldWeight.flatMap { weight in bolds.first { $0.weight == weight } } ?? bolds.min { $0.weight < $1.weight } ?? face
        }
        if traits & unitalic != 0 {
            slant = false
        } else if traits & italic != 0, target.slanted != nil {
            slant = true
        }
        return self.name(of: target, slanted: slant && target.slanted != nil)
    }

    /// The font a name becomes with traits taken off: bold, italic or both.
    public static func removing(_ traits: UInt, from name: String) -> String {
        adding((traits & bold != 0 ? unbold : 0) | (traits & italic != 0 ? unitalic : 0), to: name)
    }

    /// The upright face of the next weight up or down in the family. A regular face is never the result, and a regular face gets no lighter.
    /// QUIRK: stepping skips the regular weight (light goes up to bold, bold down to light), regular does not step down, and the result is upright; observed on macOS 27.0.1 through NSFontManager.convertWeight(_:of:), pinned by FontManagerTests.
    public static func stepping(_ name: String, heavier: Bool) -> String {
        guard let (family, face, _) = locate(name) else { return name }
        let candidates = family.faces.filter { $0.weight != 5 }
        if heavier {
            let heavierFaces = candidates.filter { $0.weight > face.weight }
            guard let lightest = heavierFaces.map(\.weight).min(), let next = heavierFaces.first(where: { $0.weight == lightest }) else { return name }
            return next.upright
        }
        guard face.weight != 5 else { return name }
        let lighterFaces = candidates.filter { $0.weight < face.weight }
        guard let heaviest = lighterFaces.map(\.weight).max(), let next = lighterFaces.last(where: { $0.weight == heaviest }) else { return name }
        return next.upright
    }

    /// The face of a family with the traits nearest the weight: a bold face when the traits ask for bold, and its slanted font when they ask for italic. Nil for a family that is not known.
    /// QUIRK: the face nearest the weight wins, and a tie goes to the one nearer regular (5); observed on macOS 27.0.1 through NSFontManager.font(withFamily:traits:weight:size:), pinned by FontManagerTests.
    public static func choose(family name: String, traits: UInt, weight: Int) -> String? {
        guard let family = family(named: name) else { return nil }
        let pool = traits & bold != 0 ? family.faces.filter { $0.traits & bold != 0 } : family.faces
        guard let face = nearest(in: pool, to: weight) else { return nil }
        return self.name(of: face, slanted: traits & italic != 0)
    }

    private static func nearest(in faces: [FontFace], to weight: Int) -> FontFace? {
        faces.min { a, b in
            let (da, db) = (abs(a.weight - weight), abs(b.weight - weight))
            return da != db ? da < db : abs(a.weight - 5) < abs(b.weight - 5)
        }
    }
}
