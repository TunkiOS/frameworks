import Foundation
import ObjectiveC

@objc @implementation
extension UIPasteConfiguration {
    @nonobjc final var types: [String] = []

    /// A configuration that takes nothing.
    @objc override init() {
        super.init()
    }

    /// A configuration that takes the types.
    @objc(initWithAcceptableTypeIdentifiers:) convenience init(acceptableTypeIdentifiers: [String]) {
        self.init()
        addAcceptableTypeIdentifiers(acceptableTypeIdentifiers)
    }

    /// A configuration that takes what the class reads.
    @objc(initWithTypeIdentifiersForAcceptingClass:) convenience init(typeIdentifiersForAcceptingClass aClass: any NSItemProviderReading.Type) {
        self.init()
        addTypeIdentifiers(forAcceptingClass: aClass)
    }

    /// QUIRK: the types are archived under the key "at" as an ordered set;
    /// observed by unarchiving an archived configuration on Mac Catalyst
    /// 27.0, pinned by runInteractionTests.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        let set = coder.decodeObject(of: [NSOrderedSet.self, NSString.self], forKey: "at") as? NSOrderedSet
        types = set?.array.compactMap { $0 as? String } ?? []
        super.init()
    }

    /// Writes the types.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(NSOrderedSet(array: types), forKey: "at")
    }

    /// Configurations are read back with secure coding.
    @objc class var supportsSecureCoding: Bool { true }

    /// The types taken.
    @objc var acceptableTypeIdentifiers: [String] {
        get { types }
        set { types = PasteTypes.unique(newValue) }
    }

    /// Adds the types not yet taken.
    @objc(addAcceptableTypeIdentifiers:) func addAcceptableTypeIdentifiers(_ acceptableTypeIdentifiers: [String]) {
        types = PasteTypes.unique(types + acceptableTypeIdentifiers)
    }

    /// Adds the types the class reads, as it lists them for item providers.
    @objc(addTypeIdentifiersForAcceptingClass:) func addTypeIdentifiers(forAcceptingClass aClass: any NSItemProviderReading.Type) {
        addAcceptableTypeIdentifiers(aClass.readableTypeIdentifiersForItemProvider)
    }

    /// A new configuration with the same types.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        let copy = UIPasteConfiguration()
        copy.types = types
        return copy
    }

    /// Configurations are equal when their types are, in order.
    @objc public override func isEqual(_ object: Any?) -> Bool {
        (object as? UIPasteConfiguration)?.types == types
    }

    /// The same for equal configurations.
    @objc public override var hash: Int { types.count }
}

/// Type identifier lists without repeats.
enum PasteTypes {
    static func unique(_ types: [String]) -> [String] {
        var seen = Set<String>()
        return types.filter { seen.insert($0).inserted }
    }
}

@objc(UIPasteConfigurationSupporting) @implementation
extension UIResponder {
    /// What the responder takes when pasted into.
    @objc var pasteConfiguration: UIPasteConfiguration? {
        get { objc_getAssociatedObject(self, &pasteConfigurationKey) as? UIPasteConfiguration }
        set { objc_setAssociatedObject(self, &pasteConfigurationKey, newValue?.copy(), .OBJC_ASSOCIATION_RETAIN_NONATOMIC) }
    }
}

private nonisolated(unsafe) var pasteConfigurationKey: UInt8 = 0

@objc @implementation
extension UIPasteControl.Configuration {
    @nonobjc final var values = PasteControlLook()

    /// The default look.
    @objc override init() {
        super.init()
    }

    /// A look read back from an archive.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        let prefix = "UIPasteControlConfiguration"
        values.displayMode = UInt(bitPattern: coder.decodeInteger(forKey: prefix + "DisplayMode"))
        if coder.containsValue(forKey: prefix + "CornerStyle") { values.cornerStyle = coder.decodeInteger(forKey: prefix + "CornerStyle") }
        values.cornerRadius = coder.decodeDouble(forKey: prefix + "CornerRadius")
        if coder.containsValue(forKey: prefix + "ImagePlacement") {
            values.imagePlacement = UInt(bitPattern: coder.decodeInteger(forKey: prefix + "ImagePlacement"))
        }
        values.foreground = coder.decodeObject(of: UIColor.self, forKey: prefix + "BaseForegroundColor")
        values.background = coder.decodeObject(of: UIColor.self, forKey: prefix + "BaseBackgroundColor")
        super.init()
    }

    /// Writes the look.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        let prefix = "UIPasteControlConfiguration"
        coder.encode(Int(bitPattern: values.displayMode), forKey: prefix + "DisplayMode")
        coder.encode(values.cornerStyle, forKey: prefix + "CornerStyle")
        coder.encode(Double(values.cornerRadius), forKey: prefix + "CornerRadius")
        coder.encode(Int(bitPattern: values.imagePlacement), forKey: prefix + "ImagePlacement")
        coder.encode(values.foreground, forKey: prefix + "BaseForegroundColor")
        coder.encode(values.background, forKey: prefix + "BaseBackgroundColor")
    }

    /// Looks are read back with secure coding.
    @objc class var supportsSecureCoding: Bool { true }

    /// What the control shows.
    @objc var displayMode: UIPasteControl.DisplayMode {
        get { UIPasteControl.DisplayMode(rawValue: values.displayMode) ?? .iconAndLabel }
        set { values.displayMode = newValue.rawValue }
    }

    /// How the corners are rounded.
    @objc(cornerStyle) var __cornerStyle: __UIButtonConfigurationCornerStyle {
        get { __UIButtonConfigurationCornerStyle(rawValue: values.cornerStyle) ?? .dynamic }
        set { values.cornerStyle = newValue.rawValue }
    }

    /// The fixed corner radius.
    @objc var cornerRadius: CGFloat {
        get { values.cornerRadius }
        set { values.cornerRadius = newValue }
    }

    /// Which side of the label the icon sits on.
    @objc var imagePlacement: NSDirectionalRectEdge {
        get { NSDirectionalRectEdge(rawValue: values.imagePlacement) }
        set { values.imagePlacement = newValue.rawValue }
    }

    /// The colour of the icon and label.
    @objc var baseForegroundColor: UIColor? {
        get { values.foreground }
        set { values.foreground = newValue }
    }

    /// The colour behind them.
    @objc var baseBackgroundColor: UIColor? {
        get { values.background }
        set { values.background = newValue }
    }
}

/// A paste control's look.
struct PasteControlLook {
    var displayMode: UInt = 0
    // QUIRK: a new configuration's corners are the medium style, not dynamic;
    // observed with a probe on Mac Catalyst 27.0, pinned by runImageAndControlOverlayTests.
    var cornerStyle = __UIButtonConfigurationCornerStyle.medium.rawValue
    var cornerRadius: CGFloat = 0
    var imagePlacement = NSDirectionalRectEdge.leading.rawValue
    var foreground: UIColor?
    var background: UIColor?

    /// A copy, carried in a fresh configuration.
    func configuration() -> UIPasteControl.Configuration {
        let configuration = UIPasteControl.Configuration()
        configuration.values = self
        return configuration
    }
}

@objc @implementation
extension UIPasteControl {
    @nonobjc final var look = PasteControlLook()
    @nonobjc final weak var pasteTarget: (any UIPasteConfigurationSupporting)?

    /// A control with a copy of the look.
    @objc(initWithConfiguration:) init(configuration: UIPasteControl.Configuration) {
        look = configuration.values
        super.init(frame: .zero)
    }

    /// A control read back from an archive, with its look, and its target when that is in the archive.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        if let archived = coder.decodeObject(of: UIPasteControl.Configuration.self, forKey: "UIPasteControlConfiguration") { look = archived.values }
        pasteTarget = coder.decodeObject(forKey: "UIPasteControlTarget") as? any UIPasteConfigurationSupporting
    }

    /// Writes the control's own values, its look, and its target when that is archived too.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        coder.encode(look.configuration(), forKey: "UIPasteControlConfiguration")
        coder.encodeConditionalObject(pasteTarget, forKey: "UIPasteControlTarget")
    }

    /// A control of the frame with the default look.
    @objc(initWithFrame:) public override init(frame: CGRect) {
        super.init(frame: frame)
    }

    /// QUIRK: the control gives a new copy of its look each time; observed
    /// through -[UIPasteControl configuration] on Mac Catalyst 27.0, pinned
    /// by runInteractionTests.
    @objc var configuration: UIPasteControl.Configuration { look.configuration() }

    /// What the control pastes into.
    @objc weak var target: (any UIPasteConfigurationSupporting)? {
        get { pasteTarget }
        set { pasteTarget = newValue }
    }

    /// Pastes when the control is used, after what a program added to it.
    /// QUIRK: the control's own part is not among its targets; observed on Mac Catalyst 27.0, pinned by
    /// runControlDefaultTests.
    @objc(sendActionsForControlEvents:) public override func sendActions(for controlEvents: UIControl.Event) {
        super.sendActions(for: controlEvents)
        if controlEvents.contains(.primaryActionTriggered) { _compatPaste() }
    }

    /// The control draws nothing here, so it takes no room of its own.
    @objc public override var intrinsicContentSize: CGSize { .zero }
}

extension UIPasteControl {
    /// Pastes the general pasteboard's items the target takes into it.
    @objc func _compatPaste() {
        guard let target = pasteTarget else { return }
        let accepted = target.pasteConfiguration?.acceptableTypeIdentifiers ?? []
        let providers = UIPasteboard.general.items.map(Self.itemProvider(for:)).filter { provider in
            accepted.contains { provider.hasItemConformingToTypeIdentifier($0) }
        }
        guard !providers.isEmpty else { return }
        if target.canPaste?(providers) == false { return }
        target.paste?(itemProviders: providers)
    }

    /// A provider of a pasteboard item's representations, each as data.
    @nonobjc static func itemProvider(for item: [String: Any]) -> NSItemProvider {
        let provider = NSItemProvider()
        for (type, value) in item {
            let data: Data?
            switch value {
            case let value as Data: data = value
            case let value as String: data = Data(value.utf8)
            case let value as URL: data = Data(value.absoluteString.utf8)
            default: data = nil
            }
            guard let data else { continue }
            provider.registerDataRepresentation(forTypeIdentifier: type, visibility: .all) { completion in
                completion(data, nil)
                return nil
            }
        }
        return provider
    }
}
