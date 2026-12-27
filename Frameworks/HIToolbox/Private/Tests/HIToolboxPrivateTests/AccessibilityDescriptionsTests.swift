import HIToolboxPrivate
import Testing

@Suite struct AccessibilityDescriptionsTests {
    @Test func rolesHaveNames() {
        #expect(AccessibilityDescriptions.role("AXIncrementor") == "stepper")
        #expect(AccessibilityDescriptions.role("AXStaticText") == "text")
        #expect(AccessibilityDescriptions.role("AXButton", subrole: "AXCloseButton") == "close button")
        #expect(AccessibilityDescriptions.role("AXNothing") == nil)
        // A subrole that isn't known, or isn't the role's.
        #expect(AccessibilityDescriptions.role("AXButton", subrole: "AXNothing") == nil)
        #expect(AccessibilityDescriptions.role("AXSlider", subrole: "AXCloseButton") == nil)
    }

    @Test func actionsHaveNames() {
        #expect(AccessibilityDescriptions.action("AXShowMenu") == "show menu")
        #expect(AccessibilityDescriptions.action("AXNothing") == nil)
    }
}
