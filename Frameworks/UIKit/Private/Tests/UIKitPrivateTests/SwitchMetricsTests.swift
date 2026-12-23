import Testing
@testable import UIKitPrivate

@Test func switchMetrics() {
    #expect(SwitchMetrics.slidingSize(macIdiom: true) == (68, 30))
    #expect(SwitchMetrics.slidingSize(macIdiom: false) == (63, 28))
    #expect(SwitchMetrics.checkboxWidth(titleWidth: 0) == 16)
    #expect(SwitchMetrics.checkboxWidth(titleWidth: 32.1953125) == 54.5)
    #expect(SwitchMetrics.checkboxWidth(titleWidth: 54.513671875) == 77)
    #expect(SwitchMetrics.checkboxWidth(titleWidth: 8.7470703125) == 31)
    #expect(SwitchMetrics.checkboxWidth(titleWidth: 183.396484375) == 205.5)
}
