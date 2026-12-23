import Testing
@testable import UIKitPrivate

@Test func traitChangeReachesWatchingRegistrations() {
    let watched: [Set<String>] = [["UITraitUserInterfaceStyle"], ["UITraitHorizontalSizeClass"], ["UITraitUserInterfaceStyle", "UITraitDisplayScale"], []]
    #expect(TraitChangeMatching.registrations(watched, changed: ["UITraitUserInterfaceStyle"]) == [0, 2])
    #expect(TraitChangeMatching.registrations(watched, changed: ["UITraitDisplayScale", "UITraitHorizontalSizeClass"]) == [1, 2])
    #expect(TraitChangeMatching.registrations(watched, changed: ["UITraitLegibilityWeight"]).isEmpty)
    #expect(TraitChangeMatching.registrations(watched, changed: []).isEmpty)
}

@Test func traitActionArguments() {
    #expect(TraitChangeMatching.argumentCount(of: "update") == 0)
    #expect(TraitChangeMatching.argumentCount(of: "update:") == 1)
    #expect(TraitChangeMatching.argumentCount(of: "update:previous:") == 2)
    #expect(TraitChangeMatching.argumentCount(of: "a:b:c:") == 2)
}

@Test func overridesLaidOverContainerValues() {
    let container = TraitValues(["UITraitUserInterfaceStyle": .integer(1), "UITraitDisplayScale": .float(2)])
    let overrides = TraitValues(["UITraitUserInterfaceStyle": .integer(2)])
    let result = container.overlaid(with: overrides)
    #expect(result["UITraitUserInterfaceStyle"] == .integer(2))
    #expect(result["UITraitDisplayScale"] == .float(2))
    #expect(result.changed(from: container) == ["UITraitUserInterfaceStyle"])
}

@Test func traitArchiveKeys() {
    let traits = TraitValues([
        "UITraitDisplayScale": .float(3), "UITraitUserInterfaceStyle": .integer(2),
        "UITraitLayoutDirection": .integer(1), "UITraitTypesettingLanguage": .object("fr"),
        "UITraitListEnvironment": .integer(5), "UITraitPreferredContentSizeCategory": .object("UICTContentSizeCategoryXL"),
    ])
    let entries = TraitArchive.entries(of: traits)
    let byKey = Dictionary(uniqueKeysWithValues: entries.map { ($0.key, $0.value) })
    #expect(byKey["UITraitCollectionBuiltinTrait-_UITraitNameDisplayScale"] == .real(3))
    #expect(byKey["UITraitCollectionBuiltinTrait-_UITraitNameUserInterfaceStyle"] == .integer(2))
    #expect(byKey["UITraitCollectionBuiltinTrait-_UITraitNameUserInterfaceLayoutDirection"] == .integer(1))
    #expect(byKey["UITraitCollectionBuiltinTrait-_UITraitNamePreferredContentSizeCategory"] == .integer(5))
    #expect(byKey["UITrait-UITraitTypesettingLanguage"] == .string("fr"))
    #expect(byKey["UITrait-UITraitListEnvironment"] == .integer(5))
    #expect(Set(TraitArchive.encodedKeys(of: entries)) == ["UITrait-UITraitTypesettingLanguage", "UITrait-UITraitListEnvironment"])
    #expect(TraitArchive.traits(from: byKey) == traits)
}

@Test func traitArchiveContentSizes() {
    #expect(TraitArchive.contentSizeCode("UICTContentSizeCategoryXS") == 1)
    #expect(TraitArchive.contentSizeCode("UICTContentSizeCategoryXXXL") == 7)
    #expect(TraitArchive.contentSizeCode("UICTContentSizeCategoryAccessibilityM") == 65536)
    #expect(TraitArchive.contentSizeCode("UICTContentSizeCategoryAccessibilityXXXL") == 65540)
    #expect(TraitArchive.contentSizeCode("_UICTContentSizeCategoryUnspecified") == nil)
    #expect(TraitArchive.contentSizeCategory(4) == "UICTContentSizeCategoryL")
    #expect(TraitArchive.contentSizeCategory(65537) == "UICTContentSizeCategoryAccessibilityL")
    #expect(TraitArchive.contentSizeCategory(0) == nil)
    #expect(TraitArchive.contentSizeCategory(65545) == nil)
}

@Test func laterTraitDefaults() {
    for name in ["ListEnvironment", "SplitViewControllerLayoutEnvironment", "TabAccessoryEnvironment", "NavigationTitleAlignment"] {
        let definition = BuiltInTraits.definition("UITrait" + name)
        #expect(definition?.name == name)
        #expect(definition?.defaultValue == .integer(0))
    }
    #expect(BuiltInTraits.definition("UITraitListEnvironment")?.affectsColorAppearance == true)
    #expect(!BuiltInTraits.all.contains { $0.name == "ListEnvironment" })
}
