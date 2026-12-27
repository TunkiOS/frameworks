import Foundation

@available(iOS 26.0, macCatalyst 26.0, *)
@objc @implementation
extension UIMainMenuSystem {
    /// The main menu system.
    ///
    /// QUIRK: the same object as `UIMenuSystem.main`; observed on Mac
    /// Catalyst 27.0, pinned by `testMainMenuSystem`.
    @objc(sharedSystem) class var shared: UIMainMenuSystem { UIMenuSystem.main as! UIMainMenuSystem }

    /// Keeps both and builds the menu bar again when next asked for it. The
    /// handler is not called here.
    ///
    /// QUIRK: the handler is not called before this returns; observed on
    /// Mac Catalyst 27.0, pinned by `testMainMenuSystem`.
    @objc(setBuildConfiguration:buildHandler:)
    func __setBuild(_ configuration: UIMainMenuSystem.Configuration, buildHandler: ((any UIMenuBuilder) -> Void)?) {
        systemRecord.configuration = configuration
        systemRecord.buildHandler = buildHandler
        setNeedsRebuild()
    }

    /// The configuration last set.
    @objc var _compatConfiguration: UIMainMenuSystem.Configuration? { systemRecord.configuration as? UIMainMenuSystem.Configuration }
}

@available(iOS 26.0, macCatalyst 26.0, *)
@objc @implementation
extension UIMenuSystem.FindElementGroupConfiguration {
    /// What the elements are for.
    @objc var style: UIMenuSystem.FindElementGroupConfiguration.Style = .automatic

    /// Another one of the same style. The class conforms to NSCopying without a declaration (UndeclaredConformances.m).
    @objc(copyWithZone:) final func copy(with zone: NSZone?) -> Any {
        let copy = UIMenuSystem.FindElementGroupConfiguration()
        copy.style = style
        return copy
    }
}

@available(iOS 26.0, macCatalyst 26.0, *)
@objc @implementation
extension UIMainMenuSystem.Configuration {
    /// Opening another window.
    @objc var newScenePreference: UIMenuSystem.ElementGroupPreference = .automatic
    /// What is done with a document.
    @objc var documentPreference: UIMenuSystem.ElementGroupPreference = .automatic
    /// Printing.
    @objc var printingPreference: UIMenuSystem.ElementGroupPreference = .automatic
    /// Finding.
    @objc var findingPreference: UIMenuSystem.ElementGroupPreference = .automatic
    /// Which elements finding has.
    @objc let findingConfiguration = UIMenuSystem.FindElementGroupConfiguration()
    /// The toolbar.
    @objc var toolbarPreference: UIMenuSystem.ElementGroupPreference = .automatic
    /// The sidebar.
    @objc var sidebarPreference: UIMenuSystem.ElementGroupPreference = .automatic
    /// The inspector.
    @objc var inspectorPreference: UIMenuSystem.ElementGroupPreference = .automatic
    /// The Format menu.
    @objc var textFormattingPreference: UIMenuSystem.ElementGroupPreference = .automatic

    @nonobjc private final var values: [Int] {
        [newScenePreference, documentPreference, printingPreference, findingPreference, toolbarPreference, sidebarPreference, inspectorPreference,
         textFormattingPreference].map(\.rawValue) + [findingConfiguration.style.rawValue]
    }

    /// A configuration with the same values, and a finding configuration of its own.
    @objc(copyWithZone:) public func copy(with zone: NSZone?) -> Any {
        let copy = UIMainMenuSystem.Configuration()
        copy.newScenePreference = newScenePreference
        copy.documentPreference = documentPreference
        copy.printingPreference = printingPreference
        copy.findingPreference = findingPreference
        copy.findingConfiguration.style = findingConfiguration.style
        copy.toolbarPreference = toolbarPreference
        copy.sidebarPreference = sidebarPreference
        copy.inspectorPreference = inspectorPreference
        copy.textFormattingPreference = textFormattingPreference
        return copy
    }

    /// QUIRK: configurations with the same values are equal; observed on Mac Catalyst 27.0, pinned by `testMainMenuSystem`.
    public override func isEqual(_ object: Any?) -> Bool { (object as? UIMainMenuSystem.Configuration)?.values == values }
    public override var hash: Int { values.hashValue }

    /// The choices for the standard menus.
    @nonobjc final var choices: StandardMenuChoices {
        StandardMenuChoices(newScene: newScenePreference != .removed, document: documentPreference != .removed, printing: printingPreference != .removed,
                            finding: findingPreference != .removed, search: findingConfiguration.style == .search,
                            replacing: findingConfiguration.style != .nonEditableText, toolbar: toolbarPreference != .removed,
                            sidebar: sidebarPreference != .removed, inspector: inspectorPreference != .removed, format: textFormattingPreference != .removed)
    }
}

/// Which of the standard elements a menu bar has; all of them by default.
struct StandardMenuChoices {
    var newScene = true, document = true, printing = true, finding = true
    /// Whether finding is one element, and whether it replaces too.
    var search = false, replacing = true
    var toolbar = true, sidebar = true, inspector = true, format = true
}
