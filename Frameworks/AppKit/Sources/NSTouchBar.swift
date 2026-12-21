#if os(macOS)
import AppKitPrivate
import Foundation
import ObjectiveC

/// Whether the application adds a "Customize Touch Bar" menu item.
nonisolated(unsafe) private var automaticCustomizeMenuItem = false

/// The key responders keep their bars under.
nonisolated(unsafe) private var responderTouchBarKey: UInt8 = 0

/// The key of a view's allowed touch types.
nonisolated(unsafe) private var allowedTouchTypesKey: UInt8 = 0

private final class TouchBarState {
    var customizationIdentifier: NSTouchBar.CustomizationIdentifier?
    var allowedIdentifiers: [NSTouchBarItem.Identifier] = []
    var requiredIdentifiers: [NSTouchBarItem.Identifier] = []
    var defaultIdentifiers: [NSTouchBarItem.Identifier] = []
    var principalIdentifier: NSTouchBarItem.Identifier?
    var escapeIdentifier: NSTouchBarItem.Identifier?
    var templateItems: Set<NSTouchBarItem> = []
    weak var delegate: NSTouchBarDelegate?
    /// Items made by the delegate or for the standard identifiers, kept so
    /// that the bar answers the same item each time.
    var madeItems: [NSTouchBarItem.Identifier: NSTouchBarItem] = [:]
}

@objc @implementation
extension NSTouchBar {
    @nonobjc private var bar = TouchBarState()

    /// An empty bar.
    override init() {
        super.init()
    }

    /// A bar read from an archive: its identifiers and template items.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        func identifiers(_ key: String) -> [NSTouchBarItem.Identifier] {
            let list = coder.decodeObject(of: [NSArray.self, NSString.self], forKey: key) as? [String] ?? []
            return list.map { NSTouchBarItem.Identifier(rawValue: $0) }
        }
        bar.customizationIdentifier = coder.decodeObject(of: NSString.self, forKey: TouchBarArchiveKey.customization) as String?
        bar.allowedIdentifiers = identifiers(TouchBarArchiveKey.allowed)
        bar.requiredIdentifiers = identifiers(TouchBarArchiveKey.required)
        bar.defaultIdentifiers = identifiers(TouchBarArchiveKey.defaults)
        bar.principalIdentifier = (coder.decodeObject(of: NSString.self, forKey: TouchBarArchiveKey.principal) as String?)
            .map { NSTouchBarItem.Identifier(rawValue: $0) }
        bar.escapeIdentifier = (coder.decodeObject(of: NSString.self, forKey: TouchBarArchiveKey.escape) as String?)
            .map { NSTouchBarItem.Identifier(rawValue: $0) }
        let items = coder.decodeObject(of: [NSArray.self, NSTouchBarItem.self], forKey: TouchBarArchiveKey.templates) as? [NSTouchBarItem]
        bar.templateItems = Set(items ?? [])
    }

    /// Writes the identifiers and the template items.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(bar.customizationIdentifier as NSString?, forKey: TouchBarArchiveKey.customization)
        coder.encode(bar.allowedIdentifiers.map(\.rawValue) as NSArray, forKey: TouchBarArchiveKey.allowed)
        coder.encode(bar.requiredIdentifiers.map(\.rawValue) as NSArray, forKey: TouchBarArchiveKey.required)
        coder.encode(bar.defaultIdentifiers.map(\.rawValue) as NSArray, forKey: TouchBarArchiveKey.defaults)
        coder.encode(bar.principalIdentifier?.rawValue as NSString?, forKey: TouchBarArchiveKey.principal)
        coder.encode(bar.escapeIdentifier?.rawValue as NSString?, forKey: TouchBarArchiveKey.escape)
        coder.encode(Array(bar.templateItems) as NSArray, forKey: TouchBarArchiveKey.templates)
    }

    /// The name customizations are kept under.
    @objc var customizationIdentifier: NSTouchBar.CustomizationIdentifier? {
        get { bar.customizationIdentifier }
        set { bar.customizationIdentifier = newValue }
    }

    /// The items the user may add.
    @objc var customizationAllowedItemIdentifiers: [NSTouchBarItem.Identifier] {
        get { bar.allowedIdentifiers }
        set { bar.allowedIdentifiers = newValue }
    }

    /// The items the user may not take away.
    @objc var customizationRequiredItemIdentifiers: [NSTouchBarItem.Identifier] {
        get { bar.requiredIdentifiers }
        set { bar.requiredIdentifiers = newValue }
    }

    /// The items shown before customizing.
    @objc var defaultItemIdentifiers: [NSTouchBarItem.Identifier] {
        get { bar.defaultIdentifiers }
        set { bar.defaultIdentifiers = newValue }
    }

    /// The items shown: the default ones, since no customization is kept here.
    @objc var itemIdentifiers: [NSTouchBarItem.Identifier] { bar.defaultIdentifiers }

    /// The item kept in the middle.
    @objc var principalItemIdentifier: NSTouchBarItem.Identifier? {
        get { bar.principalIdentifier }
        set { bar.principalIdentifier = newValue }
    }

    /// The item in place of the escape key.
    @objc var escapeKeyReplacementItemIdentifier: NSTouchBarItem.Identifier? {
        get { bar.escapeIdentifier }
        set { bar.escapeIdentifier = newValue }
    }

    /// The items used before asking the delegate.
    @objc var templateItems: Set<NSTouchBarItem> {
        get { bar.templateItems }
        set { bar.templateItems = newValue }
    }

    /// The object that makes items.
    @objc weak var delegate: NSTouchBarDelegate? {
        get { bar.delegate }
        set { bar.delegate = newValue }
    }

    /// The item for an identifier: a template item, one made before, a space
    /// the bar makes itself, or the delegate's, which is kept.
    /// QUIRK: the delegate is asked for any identifier the bar has no item
    /// for, listed or not, and a nil answer is asked again next time, as the
    /// system's bar did on macOS 27.0.1; pinned by TouchBarTests.
    @objc(itemForIdentifier:) func item(forIdentifier identifier: NSTouchBarItem.Identifier) -> NSTouchBarItem? {
        let template = bar.templateItems.first { $0.identifier == identifier }
        switch touchBarItemSource(for: identifier.rawValue, inTemplates: template != nil, alreadyMade: bar.madeItems[identifier] != nil) {
        case .template:
            return template
        case .made:
            return bar.madeItems[identifier]
        case .standard:
            let made = NSTouchBarItem(identifier: identifier)
            bar.madeItems[identifier] = made
            return made
        case .delegate:
            guard let made = bar.delegate?.touchBar?(self, makeItemForIdentifier: identifier) else { return nil }
            bar.madeItems[identifier] = made
            return made
        }
    }

    /// Whether the platform's Touch Bar shows the bar.
    @objc(visible) var isVisible: Bool {
        @objc(isVisible) get { TouchBarSinks.current.isShowing(self) }
    }

    /// Whether the View menu gets a "Customize Touch Bar" item; no unless set.
    @objc(automaticCustomizeTouchBarMenuItemEnabled) class var isAutomaticCustomizeTouchBarMenuItemEnabled: Bool {
        @objc(isAutomaticCustomizeTouchBarMenuItemEnabled) get { automaticCustomizeMenuItem }
        @objc(setAutomaticCustomizeTouchBarMenuItemEnabled:) set { automaticCustomizeMenuItem = newValue }
    }
}

@objc(NSTouchBarProvider) @implementation
extension NSResponder {
    /// The responder's bar: one set, or the one makeTouchBar makes the first
    /// time it is read, which is kept.
    @objc var touchBar: NSTouchBar? {
        get {
            if let kept = objc_getAssociatedObject(self, &responderTouchBarKey) as? NSTouchBar { return kept }
            let made = makeTouchBar()
            if let made { objc_setAssociatedObject(self, &responderTouchBarKey, made, .OBJC_ASSOCIATION_RETAIN_NONATOMIC) }
            return made
        }
        set { objc_setAssociatedObject(self, &responderTouchBarKey, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC) }
    }

    /// None; subclasses make their bars here.
    @objc func makeTouchBar() -> NSTouchBar? { nil }
}

@objc(NSTouchBar) @implementation
extension NSView {
    /// The touches the view takes; direct ones unless set.
    @objc var allowedTouchTypes: NSTouch.TouchTypeMask {
        get {
            (objc_getAssociatedObject(self, &allowedTouchTypesKey) as? NSNumber)
                .map { NSTouch.TouchTypeMask(rawValue: $0.uintValue) } ?? .direct
        }
        set { objc_setAssociatedObject(self, &allowedTouchTypesKey, NSNumber(value: newValue.rawValue), .OBJC_ASSOCIATION_RETAIN_NONATOMIC) }
    }
}
#endif
