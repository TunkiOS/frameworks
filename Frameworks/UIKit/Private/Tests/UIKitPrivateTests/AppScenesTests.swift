import Foundation
import Testing
@testable import UIKitPrivate

// Application state, scenes, traits, the system palette and image lookup.
// Expected values marked as observed were recorded from the system's UIKit
// on Mac Catalyst 27.0.

@Test func backgroundTasksCountFromOne() {
    var ledger = BackgroundTaskLedger()
    let first = ledger.begin(name: "a", expiration: nil)
    let second = ledger.begin(name: nil, expiration: nil)
    #expect(first == 1 && second == 2)
    #expect(ledger.active == [1, 2])
    let ended = ledger.end(first)
    let endedAgain = ledger.end(first)
    #expect(ended)
    #expect(!endedAgain)
    #expect(ledger.task(second) != nil)
}

@Test func expiringRunsHandlersAndEndsTasks() {
    var ledger = BackgroundTaskLedger()
    var ran = 0
    _ = ledger.begin(name: nil) { ran += 1 }
    _ = ledger.begin(name: nil) { ran += 1 }
    let expired = ledger.expireAll()
    #expect(expired == 2)
    #expect(ran == 2)
    #expect(ledger.active.isEmpty)
}

@Test func statusBarFrame() {
    var bar = StatusBarState()
    let shown = bar.frame(screenWidth: 390, height: 20)
    #expect(shown.width == 390 && shown.height == 20 && shown.y == 0)
    bar.hidden = true
    let hidden = bar.frame(screenWidth: 390, height: 20)
    #expect(hidden.width == 0 && hidden.height == 0)
}

@Test func orientationMasks() {
    #expect(InterfaceOrientations.mask(of: 1) == 2)
    #expect(InterfaceOrientations.allButUpsideDown == 26)
    #expect(InterfaceOrientations.mask(names: ["UIInterfaceOrientationPortrait", "UIInterfaceOrientationLandscapeLeft"]) == 2 | 16)
    #expect(InterfaceOrientations.mask(names: ["Nonsense"]) == 0)
}

@Test func sceneManifestReading() {
    let info: [String: Any] = ["UIApplicationSceneManifest": [
        "UIApplicationSupportsMultipleScenes": true,
        "UISceneConfigurations": ["UIWindowSceneSessionRoleApplication": [
            ["UISceneConfigurationName": "Main", "UISceneDelegateClassName": "SceneDelegate"],
            ["UISceneConfigurationName": "Other", "UISceneStoryboardFile": "Other"],
        ]],
    ]]
    let manifest = SceneManifest(info: info)
    #expect(manifest?.supportsMultipleScenes == true)
    #expect(manifest?.configuration(role: "UIWindowSceneSessionRoleApplication", name: nil)?.name == "Main")
    #expect(manifest?.configuration(role: "UIWindowSceneSessionRoleApplication", name: "Other")?.storyboardName == "Other")
    #expect(manifest?.configuration(role: "Missing", name: nil) == nil)
    #expect(SceneManifest(info: [:]) == nil)
}

@Test func sceneStepsUpAndDown() {
    #expect(SceneLifecycle.steps(from: .unattached, to: .foregroundActive) == [.willConnect, .willEnterForeground, .didBecomeActive])
    #expect(SceneLifecycle.steps(from: .foregroundActive, to: .background) == [.willResignActive, .didEnterBackground])
    #expect(SceneLifecycle.steps(from: .foregroundActive, to: .unattached) == [.willResignActive, .didEnterBackground, .didDisconnect])
    #expect(SceneLifecycle.steps(from: .background, to: .background).isEmpty)
    #expect(SceneLifecycle.sceneState(forApplicationState: 2) == .background)
}

@Test func builtInTraitDefaults() {
    // Observed: the defaults each trait class reports.
    #expect(BuiltInTraits.definition("UITraitUserInterfaceIdiom")?.defaultValue == .integer(-1))
    #expect(BuiltInTraits.definition("UITraitUserInterfaceStyle")?.defaultValue == .integer(0))
    #expect(BuiltInTraits.definition("UITraitDisplayScale")?.defaultValue == .float(0))
    #expect(BuiltInTraits.definition("UITraitPreferredContentSizeCategory")?.defaultValue == .object("_UICTContentSizeCategoryUnspecified"))
    #expect(BuiltInTraits.definition("UITraitTypesettingLanguage")?.defaultValue == .object(nil))
    #expect(BuiltInTraits.all.filter(\.affectsColorAppearance).map(\.name).sorted()
            == ["AccessibilityContrast", "ActiveAppearance", "DisplayGamut", "UserInterfaceIdiom", "UserInterfaceLevel", "UserInterfaceStyle"])
}

@Test func traitValuesMergeAndCompare() {
    let dark = TraitValues(["UITraitUserInterfaceStyle": .integer(2)])
    let scaled = TraitValues(["UITraitDisplayScale": .float(2)])
    let both = TraitValues.merged([dark, scaled])
    #expect(both.contains(dark) && both.contains(scaled))
    #expect(both.changed(from: dark) == ["UITraitDisplayScale"])
    #expect(TraitValues.merged([dark, TraitValues(["UITraitUserInterfaceStyle": .integer(1)])])["UITraitUserInterfaceStyle"] == .integer(1))
}

@Test func traitDescriptionOrder() {
    // Observed: the order of a collection's description.
    let values = TraitValues(["UITraitUserInterfaceStyle": .integer(2), "UITraitDisplayScale": .float(2),
                              "UITraitHorizontalSizeClass": .integer(1)])
    #expect(TraitDescription.describe(values) == "DisplayScale = 2, HorizontalSizeClass = Compact, UserInterfaceStyle = Dark")
}

@Test func traitDescriptionSpellings() {
    // Observed: how values are spelled, and which are left out.
    #expect(TraitDescription.describe(TraitValues(["UITraitUserInterfaceIdiom": .integer(4)])) == "UserInterfaceIdiom = Watch")
    #expect(TraitDescription.describe(TraitValues(["UITraitUserInterfaceIdiom": .integer(-1)])) == "")
    #expect(TraitDescription.describe(TraitValues(["UITraitLayoutDirection": .integer(1)])) == "UserInterfaceLayoutDirection = RTL")
    #expect(TraitDescription.describe(TraitValues(["UITraitLegibilityWeight": .integer(1)])) == "")
    #expect(TraitDescription.describe(TraitValues(["UITraitDisplayScale": .float(2.5)])) == "DisplayScale = 2.5")
    #expect(TraitDescription.describe(TraitValues(["UITraitPreferredContentSizeCategory": .object("UICTContentSizeCategoryAccessibilityXL")]))
            == "PreferredContentSizeCategory = AccessibilityXL")
    #expect(TraitDescription.describe(TraitValues(["UITraitImageDynamicRange": .integer(0)])) == "ImageDynamicRange = 0")
}

@Test func contentSizeOrdering() {
    #expect(ContentSizeCategories.compare("UICTContentSizeCategoryS", "UICTContentSizeCategoryL") < 0)
    #expect(ContentSizeCategories.compare("UICTContentSizeCategoryL", "UICTContentSizeCategoryL") == 0)
    #expect(ContentSizeCategories.isAccessibility("UICTContentSizeCategoryAccessibilityM"))
    #expect(!ContentSizeCategories.isAccessibility(ContentSizeCategories.large))
}

@Test func systemPaletteValues() {
    // Observed: resolved system colors in light, dark and high contrast.
    let blue = SystemColorPalette.value("systemBlue", in: ColorAppearance())
    #expect(blue == ColorValue(red: 0, green: 136 / 255, blue: 1, alpha: 1))
    let darkBlue = SystemColorPalette.value("systemBlue", in: ColorAppearance(dark: true))
    #expect(darkBlue?.green == 145.0 / 255)
    let label = SystemColorPalette.value("label", in: ColorAppearance(dark: true, highContrast: true))
    #expect(label == ColorValue(red: 1, green: 1, blue: 1, alpha: 1))
    #expect(SystemColorPalette.value("nonsense", in: ColorAppearance()) == nil)
    #expect(ColorAppearance(userInterfaceStyle: 2, accessibilityContrast: 1) == ColorAppearance(dark: true, highContrast: true))
    #expect(ColorAppearance(userInterfaceStyle: 0, accessibilityContrast: -1) == ColorAppearance())
}

@Test func imageFileCandidates() {
    let list = ImageFileLookup.candidates(for: "icon", screenScale: 3, idiomSuffix: "iphone").map(\.file)
    #expect(Array(list.prefix(6)) == ["icon@3x~iphone.png", "icon@3x.png", "icon@2x~iphone.png", "icon@2x.png", "icon~iphone.png", "icon.png"])
    #expect(ImageFileLookup.candidates(for: "photo.jpg", screenScale: 1, idiomSuffix: nil).map(\.file) == ["photo.jpg"])
    #expect(ImageFileLookup.candidates(for: "icon@2x", screenScale: 3, idiomSuffix: nil).first?.scale == 2)
    #expect(ImageFileLookup.scale(ofFile: "icon@3x.png") == 3)
    #expect(ImageFileLookup.scale(ofFile: "icon.png") == 1)
}

@Test func symbolConfigurationLayering() {
    var base = SymbolConfigurationValues()
    base.pointSize = 20
    base.weight = 7
    var other = SymbolConfigurationValues()
    other.scale = 3
    other.coloring = .multicolor
    let applied = base.applying(other)
    #expect(applied.pointSize == 20 && applied.weight == 7 && applied.scale == 3 && applied.coloring == .multicolor)
    #expect(applied.contains(base))
    var weightOnly = SymbolConfigurationValues()
    weightOnly.weight = 1
    #expect(applied.removing(weightOnly).weight == 0)
    #expect(SymbolConfigurationValues().isEmpty)
}
