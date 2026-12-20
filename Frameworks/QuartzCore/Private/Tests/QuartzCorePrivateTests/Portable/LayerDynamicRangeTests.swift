import Testing
@testable import QuartzCorePrivate

@Test func dynamicRangePreferences() {
    var state = LayerDynamicRange()
    #expect(!state.wantsExtendedContent)
    #expect(state.preferredRange == "standard")
    #expect(state.toneMapMode == "automatic")
    #expect(state.headroom == 0)
    state.wantsExtendedContent = true
    state.preferredRange = "constrainedHigh"
    state.toneMapMode = "never"
    state.headroom = -1
    #expect(state.wantsExtendedContent)
    #expect(state.preferredRange == "constrainedHigh")
    #expect(state.toneMapMode == "never")
    #expect(state.headroom == -1)
    state.preferredRange = "unknown"
    state.toneMapMode = "unknown"
    #expect(state.preferredRange == "standard")
    #expect(state.toneMapMode == "automatic")
    #expect(state.wantsExtendedContent)
}
