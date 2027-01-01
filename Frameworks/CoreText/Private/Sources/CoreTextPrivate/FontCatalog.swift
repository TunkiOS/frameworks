import Foundation
import SwiftText
import SwiftTextCatalog
import SwiftTextFont

/// The fonts there are, by the name the framework has for them.
public typealias FontCatalog = SwiftTextCatalog.FontCatalog

/// What the system says of its fonts.
private struct SystemRules: FontCatalogRules {
    // QUIRK: the fonts a system comes with are lighter and less heavy than others of their classes. Observed on
    // macOS 27.0.1 in the traits of its fonts, against those of one of them opened from data;
    // SizedFontTests.weightsOfSystemFonts pins it.
    private static let weights = [-0.8, -0.8, -0.6, -0.4, 0, 0.23, 0.3, 0.4, 0.56, 0.62, 0.62]

    /// Fonts of the system that are in none of the folders FontConfig looks in.
    let otherFiles = ["/System/Library/PrivateFrameworks/FontServices.framework/Resources/Reserved/PingFangUI.ttc"]

    func traits(_ traits: FontTraits, weightClass: Double?, name: String, family: String, path: String?) -> FontTraits {
        guard let path, FontLocation(.file(path)).isOfSystem else { return traits }
        var traits = traits
        // QUIRK: only the places on its axes that a font names are like that; those between have the usual weights. Observed on macOS 27.0.1 with
        // three fonts at 33 weights each; SizedFontTests.weightsOfSystemFonts pins it.
        let isBetween = name.contains("_wght")
        if let weightClass { traits.setWeight(FontTraits.weight(class: weightClass, in: isBetween ? nil : SystemRules.weights)) }
        return KnownFonts.traits(traits, ofFont: name, family: family)
    }
}

extension FontCatalog {
    /// The fonts of this machine and program.
    public static let shared = FontCatalog(rules: SystemRules())

    /// An open face, as the list would have it.
    public static func entry(_ face: Typeface) -> Entry {
        Entry(name: face.name, family: face.family, style: face.style, fullName: face.fullName, traits: face.traits, location: face.location)
    }

    /// The fonts of a face: one for each place on its axes that it names, in its order, else the face alone. None is opened.
    public static func entries(_ face: Typeface) -> [Entry] {
        guard !face.tables.instances.isEmpty else { return [entry(face)] }
        return face.tables.instances.map { instance in
            let tables = face.tables.at(instance.location), name = tables.variedPostScriptName ?? tables.fullName ?? "Unknown"
            var location = face.location
            location.variations = tables.variations
            return Entry(name: name, family: tables.family ?? name, style: tables.style ?? "Regular", fullName: tables.fullName ?? name,
                         traits: shared.traits(of: tables, path: location.path), location: location)
        }
    }

    /// The font of a PostScript name, a full name, or a variable font's name with a place on its axes.
    public func typeface(named name: String) -> Typeface? { location(named: name).flatMap(Typeface.open) }

    /// The languages a font has the letters of, in order.
    public func languages(of face: Typeface) -> [String] { languages(of: face.location) }

    /// The face of a family with some of the traits of another and some changed, by their bits; nil where none has them.
    public func face(ofFamily family: String, like traits: FontTraits, setting value: UInt32, in mask: UInt32) -> Entry? {
        self.face(ofFamily: family, like: traits, setting: FontTraits.Kinds(symbolic: value), in: FontTraits.Kinds(symbolic: mask))
    }

    /// Adds a font that is in memory. One that is there already may be added again.
    public func register(_ face: Typeface) { register(face.location) }

    /// Takes a font that was added away.
    public func unregister(_ face: Typeface) throws(RegistrationError) { try unregister(name: face.name) }

    // MARK: Standing in

    /// The font used where the one asked for isn't there.
    public var defaultTypeface: Typeface? {
        location(ofFirst: ["Helvetica", "LiberationSans", "Arimo-Regular", "NimbusSans-Regular", "DejaVuSans"], orGeneric: "sans-serif").flatMap(Typeface.open)
    }
    /// Whether a name is one that a program can't ask a font by: a program that does is given ``hiddenStandIn``.
    /// QUIRK: a name that begins with a dot is of no font, whether or not a font has it, but for those that stand for the
    /// system's. Observed on macOS 27.0.1 with CTFontCreateWithName and descriptors of 40 such names; checkHiddenNames pins it.
    public static func isHidden(_ name: String) -> Bool { name.hasPrefix(".") && !name.hasPrefix(SystemRole.prefix) }
    /// The font given for a name that ``isHidden(_:)``.
    public var hiddenStandIn: Typeface? { typeface(named: "TimesNewRomanPSMT") ?? defaultTypeface }
    /// The font whose letters are all as wide, for user interfaces.
    public var monospacedTypeface: Typeface? { location(ofFirst: ["Menlo-Regular", "LiberationMono", "DejaVuSansMono"], orGeneric: "monospace").flatMap(Typeface.open) }
    /// The font of user interfaces.
    public var systemTypeface: Typeface? { location(ofFirst: [".SFNS-Regular", ".SFUI-Regular", "Inter-Regular"]).flatMap(Typeface.open) ?? defaultTypeface }
}
