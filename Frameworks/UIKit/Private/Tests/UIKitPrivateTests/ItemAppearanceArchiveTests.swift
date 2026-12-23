import Testing
@testable import UIKitPrivate

@Test func itemAppearanceKeys() {
    #expect(ItemAppearanceArchive.styleKey(customized: false) == "DefaultStyle")
    #expect(ItemAppearanceArchive.styleKey(customized: true) == "CustomizedStyle")
    #expect(ItemAppearanceArchive.key(state: .normal, field: .titlePosition) == "Normal.TitlePosition")
    #expect(ItemAppearanceArchive.key(state: .focused, field: .backgroundImagePosition) == "Focused.BackgroundImagePosition")
    #expect(ItemAppearanceArchive.key(state: .selected, field: .badgeBackgroundColor) == "Selected.BadgeBackgroundColor")
    #expect(ItemAppearanceArchive.key(state: .disabled, field: .badgeTextAttributes) == "Disabled.BadgeTextAttributes")
}
