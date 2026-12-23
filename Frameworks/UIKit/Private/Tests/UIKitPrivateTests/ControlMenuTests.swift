import Testing
@testable import UIKitPrivate

@Test func menuReplacesPrimaryAction() {
    let tap = ControlEventMask.touchUpInside | ControlEventMask.primaryActionTriggered
    let shown = ControlMenus.outcome(events: tap, showsMenuAsPrimaryAction: true, hasMenu: true)
    #expect(shown.showsMenu)
    #expect(shown.events == ControlEventMask.touchUpInside | ControlEventMask.menuActionTriggered)
}

@Test func menuNotShownOtherwise() {
    let tap = ControlEventMask.touchUpInside | ControlEventMask.primaryActionTriggered
    #expect(ControlMenus.outcome(events: tap, showsMenuAsPrimaryAction: false, hasMenu: true) == .init(events: tap, showsMenu: false))
    #expect(ControlMenus.outcome(events: tap, showsMenuAsPrimaryAction: true, hasMenu: false) == .init(events: tap, showsMenu: false))
    let outside = ControlEventMask.touchUpOutside
    #expect(ControlMenus.outcome(events: outside, showsMenuAsPrimaryAction: true, hasMenu: true) == .init(events: outside, showsMenu: false))
}
