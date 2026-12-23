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
        values.displayMode = UInt(coder.decodeInteger(forKey: "displayMode"))
        values.cornerStyle = coder.decodeInteger(forKey: "cornerStyle")
        values.cornerRadius = coder.decodeDouble(forKey: "cornerRadius")
        if coder.containsValue(forKey: "imagePlacement") { values.imagePlacement = UInt(coder.decodeInteger(forKey: "imagePlacement")) }
        values.foreground = coder.decodeObject(of: UIColor.self, forKey: "baseForegroundColor")
        values.background = coder.decodeObject(of: UIColor.self, forKey: "baseBackgroundColor")
        super.init()
    }

    /// Writes the look.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(Int(values.displayMode), forKey: "displayMode")
        coder.encode(values.cornerStyle, forKey: "cornerStyle")
        coder.encode(Double(values.cornerRadius), forKey: "cornerRadius")
        coder.encode(Int(values.imagePlacement), forKey: "imagePlacement")
        coder.encode(values.foreground, forKey: "baseForegroundColor")
        coder.encode(values.background, forKey: "baseBackgroundColor")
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
        addTarget(self, action: #selector(_compatPaste), for: .primaryActionTriggered)
    }

    /// A control read back from an archive, with the default look.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        addTarget(self, action: #selector(_compatPaste), for: .primaryActionTriggered)
    }

    /// A control of the frame with the default look.
    @objc(initWithFrame:) public override init(frame: CGRect) {
        super.init(frame: frame)
        addTarget(self, action: #selector(_compatPaste), for: .primaryActionTriggered)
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
