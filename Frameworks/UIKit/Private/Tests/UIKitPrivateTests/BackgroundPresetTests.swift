import Testing
@testable import UIKitPrivate

// What each background configuration factory starts with, as recorded from
// the class factories on Mac Catalyst 27.0.

@Test func backgroundPresetValues() {
    let recorded: [(BackgroundPreset, BackgroundPreset.Gray, Double)] = [
        (.clear, .clear, 0), (.listCell, .white, 0), (.listHeader, .clear, 0), (.listFooter, .clear, 0),
        (.listAccompaniedSidebarCell, .clear, 26), (.listPlainCell, .white, 0), (.listGroupedCell, .white, 0),
        (.listSidebarCell, .clear, 26), (.listPlainHeaderFooter, .clear, 0), (.listGroupedHeaderFooter, .clear, 26),
        (.listSidebarHeader, .clear, 26), (.button, .clear, 17),
    ]
    #expect(recorded.map(\.0) == BackgroundPreset.allCases)
    for (preset, color, radius) in recorded {
        #expect(preset.backgroundColor == color, "\(preset)")
        #expect(preset.cornerRadius == radius, "\(preset)")
        #expect(preset.strokeColor == .clear, "\(preset)")
        #expect(preset.strokeWidth == (preset == .button ? 1 : 0), "\(preset)")
    }
}

@Test func backgroundPresetNumbersFollowTheFactories() {
    // The Objective-C factories pass these numbers, in the order the header declares them.
    #expect(BackgroundPreset.clear.rawValue == 0)
    #expect(BackgroundPreset.listSidebarHeader.rawValue == 10)
    #expect(BackgroundPreset.button.rawValue == 11)
}
