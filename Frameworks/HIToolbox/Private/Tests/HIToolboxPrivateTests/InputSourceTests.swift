import HIToolboxPrivate
import Testing

// Spec: Text Input Source Services keep a set of installed sources, some
// enabled. Exactly one keyboard source (layout, input method or input mode)
// is selected; palettes and ink are selected beside it. Selecting needs a
// select-capable, enabled source, and an input mode needs its input method
// enabled; failures are paramErr (-50). Deselecting applies to palette and
// ink sources only. Enabling needs an enable-capable source, and an input
// mode needs its input method enabled. Lists without "all installed" hold the
// sources a user could pick now.

private let us = InputSourceDescriptor.usKeyboardLayout
private let french = InputSourceDescriptor(identifier: "test.keylayout.French", kind: .keyboardLayout,
                                           localizedName: "French", languages: ["fr"], isASCIICapable: true,
                                           unicodeLayout: [1, 2])
private let czech = InputSourceDescriptor(identifier: "test.keylayout.Czech", kind: .keyboardLayout,
                                          localizedName: "Czech", languages: ["cs"], isASCIICapable: true)
private let kana = InputSourceDescriptor(identifier: "test.keylayout.Kana", kind: .keyboardLayout,
                                         localizedName: "Kana", isEnableCapable: false, isSelectCapable: false)
private let method = InputSourceDescriptor(identifier: "test.inputmethod.Japanese", kind: .inputMethodWithModes,
                                           localizedName: "Japanese", languages: ["ja"], isSelectCapable: false)
private let katakana = InputSourceDescriptor(identifier: "test.inputmethod.Japanese.Katakana", kind: .inputMode,
                                             localizedName: "Katakana", languages: ["ja"],
                                             inputModeIdentifier: "test.Katakana", parentIdentifier: method.identifier)
private let palette = InputSourceDescriptor(identifier: "test.palette", kind: .characterPalette,
                                            localizedName: "Palette", languages: ["en"], isASCIICapable: true)

private func registry(enabled: Set<String> = [us.identifier, french.identifier, palette.identifier]) -> InputSourceRegistry {
    InputSourceRegistry(installed: [us, french, czech, kana, method, katakana, palette],
                        enabled: enabled, selected: us.identifier)
}

@Test func sharedRegistryHasTheUSLayoutSelected() {
    let shared = InputSourceRegistry.shared
    #expect(shared.currentKeyboardSource.identifier == "com.apple.keylayout.US")
    #expect(shared.value(.isSelected, of: us.identifier) == .boolean(true))
    #expect(shared.value(.kind, of: us.identifier) == .string("TISTypeKeyboardLayout"))
    #expect(shared.value(.category, of: us.identifier) == .string("TISCategoryKeyboardInputSource"))
    #expect(shared.value(.bundleIdentifier, of: us.identifier) == .string("com.apple.keyboardlayout.all"))
    #expect(shared.value(.inputModeIdentifier, of: us.identifier) == nil)
    #expect(shared.value(.icon, of: us.identifier) == nil)
    if case .data(let bytes) = shared.value(.unicodeKeyLayoutData, of: us.identifier) {
        #expect(!bytes.isEmpty)
    } else {
        Issue.record("The U.S. layout has layout data")
    }
}

@Test func selectingAKeyboardSourceReplacesTheSelection() throws {
    let sources = registry()
    try sources.select(french.identifier)
    #expect(sources.currentKeyboardSource == french)
    #expect(!sources.isSelected(us.identifier))
    // Selecting the selected source again changes nothing.
    try sources.select(french.identifier)
    #expect(sources.currentKeyboardSource == french)
}

@Test func selectingNeedsAnEnabledSelectableSource() {
    let sources = registry()
    #expect(throws: InputSourceError.parameter) { try sources.select(czech.identifier) }
    #expect(throws: InputSourceError.parameter) { try sources.select(method.identifier) }
    #expect(throws: InputSourceError.parameter) { try sources.select("missing") }
    #expect(sources.currentKeyboardSource == us)
}

@Test func sourcesThatCannotBeEnabledIgnoreRequests() throws {
    let sources = registry()
    try sources.enable(kana.identifier)
    try sources.select(kana.identifier)
    try sources.disable(kana.identifier)
    #expect(!sources.isEnabled(kana.identifier))
    #expect(sources.currentKeyboardSource == us)
}

@Test func inputModesNeedTheirInputMethod() throws {
    let sources = registry()
    #expect(throws: InputSourceError.parameter) { try sources.enable(katakana.identifier) }
    try sources.enable(method.identifier)
    try sources.enable(katakana.identifier)
    try sources.select(katakana.identifier)
    #expect(sources.currentKeyboardSource == katakana)
    // An enabled mode of a disabled method is enabled but not offered.
    let stranded = registry(enabled: [us.identifier, katakana.identifier])
    #expect(stranded.isEnabled(katakana.identifier))
    #expect(!stranded.sources(matching: nil, includeAllInstalled: false).contains(katakana))
    #expect(throws: InputSourceError.parameter) { try stranded.select(katakana.identifier) }
}

@Test func palettesAreSelectedBesideTheKeyboard() throws {
    let sources = registry()
    try sources.select(palette.identifier)
    #expect(sources.isSelected(palette.identifier) && sources.isSelected(us.identifier))
    try sources.deselect(palette.identifier)
    #expect(!sources.isSelected(palette.identifier))
    // Deselecting an unselected palette succeeds; a keyboard source cannot be deselected.
    try sources.deselect(palette.identifier)
    #expect(throws: InputSourceError.parameter) { try sources.deselect(us.identifier) }
}

@Test func disablingTheSelectedKeyboardSourceSelectsAnother() throws {
    let sources = registry()
    try sources.select(french.identifier)
    try sources.disable(french.identifier)
    #expect(!sources.isEnabled(french.identifier))
    #expect(sources.currentKeyboardSource == us)
    // The last keyboard source cannot go.
    #expect(throws: InputSourceError.parameter) { try sources.disable(us.identifier) }
    #expect(sources.isEnabled(us.identifier))
    // Disabling a disabled source succeeds.
    try sources.disable(czech.identifier)
}

@Test func disablingAnInputMethodMovesOffItsMode() throws {
    let sources = registry(enabled: [us.identifier, method.identifier, katakana.identifier])
    try sources.select(katakana.identifier)
    try sources.disable(method.identifier)
    #expect(sources.currentKeyboardSource == us)
    #expect(sources.isEnabled(katakana.identifier))
}

@Test func listsFilterByProperty() {
    let sources = registry()
    #expect(sources.sources(matching: nil, includeAllInstalled: false) == [us, french, palette])
    #expect(sources.sources(matching: nil, includeAllInstalled: true).count == 7)
    let layouts = sources.sources(matching: [InputSourceProperty.kind.rawValue: .string("TISTypeKeyboardLayout")],
                                  includeAllInstalled: true)
    #expect(layouts == [us, french, czech, kana])
    let selected = sources.sources(matching: [InputSourceProperty.isSelected.rawValue: .boolean(true)], includeAllInstalled: false)
    #expect(selected == [us])
    #expect(sources.sources(matching: [:], includeAllInstalled: false).count == 3)
}

@Test func listFilterSkipsUnfilterableKeysAndFindsNothingForUnknownOnes() {
    let sources = registry()
    let languages = sources.sources(matching: [InputSourceProperty.languages.rawValue: .strings(["ja"])],
                                    includeAllInstalled: false)
    #expect(languages.count == 3)
    #expect(sources.sources(matching: ["Bogus": .string("x")], includeAllInstalled: false).isEmpty)
    #expect(sources.sources(matching: [InputSourceProperty.isSelected.rawValue: .string("true")],
                            includeAllInstalled: false).isEmpty)
}

@Test func asciiCapableListHoldsKeyboardSourcesOnly() {
    #expect(registry().asciiCapableKeyboardSources == [us, french])
}

@Test func currentLayoutsFollowRecentUse() throws {
    let sources = registry(enabled: [us.identifier, french.identifier, method.identifier, katakana.identifier])
    try sources.select(french.identifier)
    try sources.select(katakana.identifier)
    #expect(sources.currentKeyboardSource == katakana)
    #expect(sources.currentKeyboardLayout == french)
    #expect(sources.currentASCIICapableKeyboardSource == french)
    #expect(sources.currentASCIICapableKeyboardLayout == french)
}

@Test func overrideNeedsALayoutAndAnInputMethod() throws {
    let sources = registry(enabled: [us.identifier, method.identifier, katakana.identifier, palette.identifier])
    #expect(throws: InputSourceError.parameter) { try sources.setKeyboardLayoutOverride(palette.identifier) }
    // With a layout selected the call succeeds and keeps nothing.
    try sources.setKeyboardLayoutOverride(kana.identifier)
    #expect(sources.keyboardLayoutOverride == nil)
    try sources.select(katakana.identifier)
    try sources.setKeyboardLayoutOverride(kana.identifier)
    #expect(sources.keyboardLayoutOverride == kana)
    #expect(sources.currentKeyboardLayout == kana)
    // Leaving the input method drops its override.
    try sources.select(us.identifier)
    try sources.select(katakana.identifier)
    #expect(sources.keyboardLayoutOverride == nil)
}

@Test func inputSourceForLanguageFallsBackOnlyForUnlistedLanguages() throws {
    let sources = registry()
    #expect(sources.source(forLanguage: "fr") == french)
    #expect(sources.source(forLanguage: "FR_ca") == french)
    #expect(sources.source(forLanguage: "en-GB") == us)
    // Listed only by sources that are not enabled.
    #expect(sources.source(forLanguage: "cs") == nil)
    #expect(sources.source(forLanguage: "cs-CZ") == nil)
    #expect(sources.source(forLanguage: "ja") == nil)
    // Listed by no installed source.
    #expect(sources.source(forLanguage: "xx") == us)
    #expect(sources.source(forLanguage: "") == nil)
    try sources.select(french.identifier)
    #expect(sources.source(forLanguage: "qaa") == french)
}

@Test func installingAddsDisabledSourcesOnce() throws {
    let sources = InputSourceRegistry(installed: [us], enabled: [us.identifier], selected: us.identifier)
    let info = InputMethodBundleInfo(bundleIdentifier: "com.example.Kana", intendedLanguage: "ja", name: "Kana",
                                     modes: [.init(inputModeIdentifier: "com.example.inputmethod.Japanese.Hiragana")])
    #expect(sources.install(info.descriptors).count == 2)
    #expect(sources.install(info.descriptors).isEmpty)
    #expect(!sources.isEnabled("com.example.Kana"))
    try sources.enable("com.example.Kana")
    try sources.enable("com.example.Kana.Japanese.Hiragana")
    try sources.select("com.example.Kana.Japanese.Hiragana")
    #expect(sources.currentKeyboardSource.kind == .inputMode)
}

@Test func inputMethodBundlesDescribeTheirSources() {
    let plain = InputMethodBundleInfo(bundleIdentifier: "com.example.Plain")
    #expect(plain.descriptors.map(\.kind) == [.inputMethodWithoutModes])
    #expect(plain.descriptors[0].identifier == "com.example.Plain")
    #expect(plain.descriptors[0].isSelectCapable)

    let modal = InputMethodBundleInfo(bundleIdentifier: "com.example.IM", sourceIdentifier: "com.example.im", intendedLanguage: "ko",
                                      modes: [.init(inputModeIdentifier: "com.example.IM.Hangul"),
                                              .init(inputModeIdentifier: "com.apple.inputmethod.Korean.Roman"),
                                              .init(inputModeIdentifier: "Other", sourceIdentifier: "com.example.other", intendedLanguage: "en")])
    let described = modal.descriptors
    #expect(described.map(\.identifier) == ["com.example.im", "com.example.IM.Hangul", "com.example.IM.Korean.Roman",
                                            "com.example.other"])
    #expect(described[0].kind == .inputMethodWithModes && !described[0].isSelectCapable)
    #expect(described[1].parentIdentifier == "com.example.im")
    #expect(described[1].languages == ["ko"] && described[3].languages == ["en"])
    #expect(described[2].inputModeIdentifier == "com.apple.inputmethod.Korean.Roman")
}
