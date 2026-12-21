#if os(macOS)
import AppKitPrivate
import Foundation

/// The settings of a symbol configuration, kept apart so that the class has no stored layout of its own to keep fixed.
final class SymbolConfigurationBox {
    var values = SymbolConfigurationValues<NSColor>()
}

@objc @implementation
extension NSImage.SymbolConfiguration {
    @nonobjc final let box = SymbolConfigurationBox()

    /// Makes a configuration that sets nothing.
    @objc public override init() { super.init() }

    /// A new configuration of the receiving class, set up by the closure.
    @nonobjc private static func make(_ cls: AnyClass, _ configure: (inout SymbolConfigurationValues<NSColor>) -> Void) -> Self {
        let made = ObjCMessage.allocate(cls).flatMap { ObjCMessage.initialize($0, NSSelectorFromString("init")) } as! Self
        configure(&made.box.values)
        return made
    }

    /// A new configuration of the same class: these settings with the other's laid over them.
    @objc(configurationByApplyingConfiguration:)
    func applying(_ configuration: NSImage.SymbolConfiguration) -> Self {
        let merged = box.values.applying(configuration.box.values)
        return Self.make(type(of: self)) { $0 = merged }
    }

    // MARK: Copying, coding and equality

    /// A new configuration equal to this one.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        let values = box.values
        return Self.make(type(of: self)) { $0 = values }
    }

    /// Configurations are archived with secure coding.
    @objc class var supportsSecureCoding: Bool { true }

    /// Writes the settings that are set.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        let values = box.values
        coder.encode(Double(values.pointSize), forKey: "SymbolPointSize")
        if values.weightIsSet { coder.encode(Double(values.weight), forKey: "SymbolWeight") }
        coder.encode(values.scale, forKey: "SymbolScale")
        if let style = values.textStyle { coder.encode(style as NSString, forKey: "SymbolTextStyle") }
        if let mode = values.renderingMode { coder.encode(mode.rawValue as NSString, forKey: "SymbolRenderingMode") }
        if let colors = values.colors { coder.encode(colors as NSArray, forKey: "SymbolColors") }
        coder.encode(values.prefersMulticolor, forKey: "SymbolPrefersMulticolor")
        coder.encode(values.variableValueMode, forKey: "SymbolVariableValueMode")
        coder.encode(values.colorRenderingMode, forKey: "SymbolColorRenderingMode")
    }

    /// Reads the settings back.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        var values = SymbolConfigurationValues<NSColor>()
        values.pointSize = CGFloat(coder.decodeDouble(forKey: "SymbolPointSize"))
        if coder.containsValue(forKey: "SymbolWeight") {
            (values.weight, values.weightIsSet) = (CGFloat(coder.decodeDouble(forKey: "SymbolWeight")), true)
        }
        values.scale = coder.decodeInteger(forKey: "SymbolScale")
        values.textStyle = coder.decodeObject(of: NSString.self, forKey: "SymbolTextStyle") as String?
        values.renderingMode = (coder.decodeObject(of: NSString.self, forKey: "SymbolRenderingMode") as String?).flatMap(SymbolRenderingMode.init(rawValue:))
        values.colors = coder.decodeArrayOfObjects(ofClass: NSColor.self, forKey: "SymbolColors")
        values.prefersMulticolor = coder.decodeBool(forKey: "SymbolPrefersMulticolor")
        values.variableValueMode = coder.decodeInteger(forKey: "SymbolVariableValueMode")
        values.colorRenderingMode = coder.decodeInteger(forKey: "SymbolColorRenderingMode")
        box.values = values
    }

    /// Whether the other is a configuration that sets the same things.
    /// QUIRK: two configurations made alike are equal, with equal hashes, while a copy is a new object; laying one
    /// over another replaces a text style with a point size and weight, or the reverse, and a hierarchical color with
    /// palette colors, or the reverse, while a preference for multicolor adds to the rendering there. Observed on
    /// macOS 27.0.1, pinned by ClassAdditionTests.
    @objc public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? NSImage.SymbolConfiguration else { return false }
        return other.box.values == box.values
    }

    /// A hash that equal configurations share.
    @objc public override var hash: Int { box.values.hashValue }
}

// The factories, which Swift sees as initializers, are written in Objective-C
// (NSImageSymbolConfigurationFactories.m); they set a new configuration up
// through these.
extension NSImage.SymbolConfiguration {
    /// Sets the point size, and the weight unless it is NaN.
    @objc(_appKitSetPointSize:weight:) func _appKitSet(pointSize: CGFloat, weight: CGFloat) {
        box.values.pointSize = pointSize
        if !weight.isNaN { (box.values.weight, box.values.weightIsSet) = (weight, true) }
    }

    /// Sets the scale.
    @objc(_appKitSetScale:) func _appKitSet(scale: Int) { box.values.scale = scale }

    /// Sets the text style.
    @objc(_appKitSetTextStyle:) func _appKitSet(textStyle: String) { box.values.textStyle = textStyle }

    /// Sets the rendering preferred: 1 monochrome, 2 hierarchical, 3 multicolor where a symbol has it.
    @objc(_appKitSetPreference:) func _appKitSet(preference: Int) {
        switch preference {
        case 1: box.values.renderingMode = .monochrome
        case 2: box.values.renderingMode = .hierarchical
        default: box.values.prefersMulticolor = true
        }
    }

    /// Sets a hierarchical rendering in the color.
    @objc(_appKitSetHierarchicalColor:) func _appKitSet(hierarchicalColor: NSColor) {
        (box.values.renderingMode, box.values.colors) = (.hierarchical, [hierarchicalColor])
    }

    /// Sets a palette rendering in the colors.
    @objc(_appKitSetPaletteColors:) func _appKitSet(paletteColors: [NSColor]) {
        (box.values.renderingMode, box.values.colors) = (.palette, paletteColors)
    }

    /// Sets how a variable value is shown.
    @objc(_appKitSetVariableValueMode:) func _appKitSet(variableValueMode: Int) { box.values.variableValueMode = variableValueMode }

    /// Sets how colors are rendered.
    @objc(_appKitSetColorRenderingMode:) func _appKitSet(colorRenderingMode: Int) { box.values.colorRenderingMode = colorRenderingMode }
}
#endif
