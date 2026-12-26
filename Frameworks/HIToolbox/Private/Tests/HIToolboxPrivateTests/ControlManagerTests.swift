import Testing
import GraphiteCore
import GraphiteControls
@testable import HIToolboxPrivate

// The Control Manager's rules over GraphiteControls, from the Control
// Manager reference: highlighting, hit testing, the root control, and
// disposing of controls with what is embedded in them.

@Suite struct ControlManagerTests {

    private let window: UInt = 0x1000
    private let button = Rect(top: 10, left: 10, bottom: 30, right: 80)

    private func model(_ address: UInt, _ rect: Rect, kind: ControlKind = .button,
                       in registry: ControlRegistry) -> ControlModel {
        let made = ControlModel(address: address, window: window, control: Control(kind: kind, bounds: rect), procID: kind.definitionID)
        registry.add(made)
        return made
    }

    @Test func highlightingFollowsTheReference() {
        let registry = ControlRegistry()
        let made = model(1, button, in: registry)
        #expect(made.hilite == 0)
        made.setHilite(10)
        #expect(made.hilite == 10)
        made.setHilite(255)
        #expect(made.hilite == 255 && !made.control.isActive)
        made.setHilite(0)
        #expect(made.hilite == 0 && made.control.isActive)
        made.setHilite(254)
        #expect(made.hilite == 254 && !made.control.isEnabled)
        made.control.enable()
        made.control.deactivate()
        #expect(made.hilite == 255)
    }

    @Test func hiddenOrInactiveControlsAreNotHit() {
        let registry = ControlRegistry()
        let made = model(1, button, in: registry)
        let inside = Point(v: 20, h: 20)
        #expect(made.part(at: inside) == 10)
        #expect(registry.find(at: inside, in: window)?.model === made)
        made.control.deactivate()
        #expect(made.part(at: inside) == 0)
        #expect(registry.find(at: inside, in: window) == nil)
        made.control.activate()
        made.control.disable()
        #expect(made.part(at: inside) == 0)
        made.control.enable()
        made.control.hide()
        #expect(made.part(at: inside) == 0)
        #expect(made.part(at: Point(v: 50, h: 50)) == 0)
    }

    @Test func theRootIsMadeOnlyInAnEmptyWindow() throws {
        let registry = ControlRegistry()
        let root = try registry.makeRoot(window: window, address: 9)
        #expect(registry.root(of: window) === root)
        #expect(throws: ToolboxStatus(-30587)) { try registry.makeRoot(window: window, address: 10) }

        let other = ControlRegistry()
        _ = model(1, button, in: other)
        #expect(throws: ToolboxStatus(-30589)) { try other.makeRoot(window: window, address: 9) }
        #expect(other.root(of: window) == nil)
    }

    @Test func disposingAContainerFreesWhatIsInItFirst() throws {
        let registry = ControlRegistry()
        let root = try registry.makeRoot(window: window, address: 9)
        let first = model(1, button, in: registry)
        let second = model(2, Rect(top: 40, left: 10, bottom: 60, right: 80), kind: .checkBox, in: registry)
        #expect(first.control.superControl === root.control && second.control.superControl === root.control)
        #expect(registry.remove(root) == [1, 2, 9])
        #expect(registry.model(at: 1) == nil && registry.root(of: window) == nil)
        #expect(registry.list(of: window).count == 0)
    }

    @Test func killingAWindowsControlsFreesEveryOne() {
        let registry = ControlRegistry()
        _ = model(1, button, in: registry)
        _ = model(2, Rect(top: 40, left: 10, bottom: 60, right: 80), in: registry)
        #expect(Set(registry.removeAll(ofWindow: window)) == [1, 2])
        #expect(registry.list(of: window).count == 0)
    }

    @Test func controlsAreFoundByTheirID() {
        let registry = ControlRegistry()
        let made = model(1, button, in: registry)
        made.control.identifier = (FourCharCode(rawValue: 0x6162_6364), 7)
        #expect(registry.control(signature: 0x6162_6364, id: 7, in: window) === made)
        #expect(registry.control(signature: 0x6162_6364, id: 8, in: window) == nil)
    }

    @Test func kindsAreTheirFourCharacterCodes() throws {
        let registry = ControlRegistry()
        let codes: [(ControlKind, UInt32)] = [(.button, 0x7075_7368), (.checkBox, 0x6362_6F78), (.radioButton, 0x7264_696F),
                                              (.scrollBar, 0x7362_6172), (.popUpMenu, 0x706F_7062)]
        for (index, (kind, code)) in codes.enumerated() {
            #expect(model(UInt(index + 1), button, kind: kind, in: registry).kindCode == code)
        }
        let other = ControlRegistry()
        #expect(try other.makeRoot(window: window, address: 9).kindCode == 0x7570_616E)
    }

    @Test func propertiesAreKeptByCreatorAndTag() throws {
        let made = model(1, button, in: ControlRegistry())
        try made.properties.set([1, 2, 3], creator: 0x7465_7374, tag: 1)
        #expect(try made.properties.value(creator: 0x7465_7374, tag: 1) == [1, 2, 3])
        #expect(throws: ToolboxStatus(-5604)) { try made.properties.value(creator: 0x7465_7374, tag: 2) }
        #expect(throws: ToolboxStatus(-5603)) { try made.properties.set([], creator: 0, tag: 1) }
    }

    @Test func aUserPaneIsHitWhereItsProcedureSays() {
        let registry = ControlRegistry()
        let pane = model(1, Rect(top: 0, left: 0, bottom: 50, right: 50), kind: .userPane, in: registry)
        #expect(pane.part(at: Point(v: 10, h: 10)) == 0)
        pane.paneHitTest = { point in point.h < 25 ? 1 : 0 }
        #expect(pane.part(at: Point(v: 10, h: 10)) == 1)
        #expect(pane.part(at: Point(v: 10, h: 30)) == 0)
        #expect(pane.part(at: Point(v: 60, h: 10)) == 0)
        #expect(pane.kindCode == 0x7570_616E && pane.control.supportsEmbedding)
        #expect(registry.find(at: Point(v: 10, h: 10), in: window)?.model === pane)
        #expect(registry.find(at: Point(v: 10, h: 30), in: window) == nil)
    }

    @Test func dataTagsFollowTheKind() {
        #expect(ControlDataTag.shape(of: ControlDataTag.text, for: .staticText) == .bytes)
        #expect(ControlDataTag.shape(of: ControlDataTag.cfString, for: .staticText) == .pointer)
        #expect(ControlDataTag.shape(of: 0x6472_6177, for: .userPane) == .pointer)
        #expect(ControlDataTag.shape(of: ControlDataTag.text, for: .button) == .unsupported)
        #expect(ControlDataTag.shape(of: 0x6472_6177, for: .staticText) == .unsupported)
        // The settings of the controls that show something: the increment
        // is an SInt32, the indeterminate flag a Boolean, the last value
        // an SInt16 (HILittleArrows.h, HIProgressViews.h, HIDisclosureViews.h).
        #expect(ControlDataTag.shape(of: ControlDataTag.increment, for: .littleArrows) == .fixed(size: 4))
        #expect(ControlDataTag.shape(of: ControlDataTag.indeterminate, for: .progressBar) == .fixed(size: 1))
        #expect(ControlDataTag.shape(of: ControlDataTag.lastValue, for: .disclosureTriangle(isLeftFacing: false)) == .fixed(size: 2))
        #expect(ControlDataTag.shape(of: ControlDataTag.increment, for: .progressBar) == .unsupported)
        #expect(ControlDataTag.shape(of: ControlDataTag.indeterminate, for: .relevanceBar) == .unsupported)
    }

    @Test func kindCodesOfTheControlsThatShowSomething() {
        let registry = ControlRegistry()
        let codes: [(ControlKind, UInt32)] = [
            (.separator, 0x7365_7061), (.progressBar, 0x7072_6762), (.relevanceBar, 0x7265_6C62),
            (.chasingArrows, 0x6361_7272), (.placard, 0x706C_6163), (.windowHeader, 0x7768_6564),
            (.windowListViewHeader, 0x7768_6564), (.littleArrows, 0x6C61_7272),
            (.disclosureTriangle(isLeftFacing: true), 0x6469_7374),
        ]
        for (index, (kind, code)) in codes.enumerated() {
            let made = ControlModel(address: UInt(0x100 + index), window: 0x3000,
                                    control: Control(kind: kind, bounds: Rect(top: 0, left: 0, bottom: 20, right: 20)))
            registry.add(made)
            #expect(made.kindCode == code)
        }
    }

    // A content record is its type, then a resource ID or a pointer with
    // no padding between. Only the picture types name a picture.

    @Test func contentRecordsNameTheirPictures() {
        #expect(ControlContent.size == 2 + MemoryLayout<UInt>.size)
        #expect(ControlContent(bytes: [1, 2, 3]) == nil)
        let handle = ControlContent.bytes(pictureHandle: 0x1234)
        #expect(handle.count == ControlContent.size)
        #expect(ControlContent(bytes: handle)?.picture == .handle(0x1234))
        #expect(ControlContent(bytes: ControlContent.bytes(pictureHandle: 0))?.picture == nil)
        #expect(ControlContent(bytes: ControlContent.none)?.type == 0)
        #expect(ControlContent(bytes: ControlContent.none)?.picture == nil)
        var resource = ControlContent.none
        withUnsafeBytes(of: Int16(3)) { resource.replaceSubrange(0 ..< 2, with: $0) }
        withUnsafeBytes(of: Int16(-200)) { resource.replaceSubrange(2 ..< 4, with: $0) }
        #expect(ControlContent(bytes: resource)?.picture == .resource(-200))
        var icon = ControlContent.bytes(pictureHandle: 0x1234)
        withUnsafeBytes(of: Int16(132)) { icon.replaceSubrange(0 ..< 2, with: $0) }
        #expect(ControlContent(bytes: icon)?.picture == nil && ControlContent(bytes: icon)?.address == 0x1234)
    }

    @Test func imageControlsKeepTheirContent() {
        #expect(ControlDataTag.shape(of: ControlDataTag.content, for: .imageWell) == .fixed(size: ControlContent.size))
        #expect(ControlDataTag.shape(of: ControlDataTag.imageWellTransform, for: .imageWell) == .fixed(size: 2))
        #expect(ControlDataTag.shape(of: ControlDataTag.pictureHandle, for: .picture(tracks: true))
            == .fixed(size: MemoryLayout<UInt>.size))
        #expect(ControlDataTag.shape(of: ControlDataTag.content, for: .picture(tracks: true)) == .unsupported)
        #expect(ControlDataTag.shape(of: ControlDataTag.content, for: .icon(tracks: false)) == .fixed(size: ControlContent.size))
        #expect(ControlDataTag.shape(of: ControlDataTag.iconAlignment, for: .icon(tracks: false)) == .fixed(size: 2))
        #expect(ControlDataTag.shape(of: ControlDataTag.content, for: .button) == .unsupported)
        let registry = ControlRegistry()
        for (address, kind, code) in [(UInt(41), ControlKind.imageWell, UInt32(0x7765_6C6C)),
                                      (42, .picture(tracks: false), 0x7069_6374), (43, .icon(tracks: true), 0x6963_6F6E)] {
            let made = ControlModel(address: address, window: 1, control: Control(kind: kind, bounds: .zero))
            registry.add(made)
            #expect(made.kindCode == code)
        }
    }

    // The control under the mouse is the frontmost visible one the point
    // is in, active or not; the root answers for nothing. A part's shape
    // is its rectangle; the meta parts are the whole control.

    @Test func theControlUnderTheMouse() throws {
        let registry = ControlRegistry()
        let list = registry.list(of: 7)
        _ = try list.createRoot()
        let box = ControlModel(address: 70, window: 7, control: Control(kind: .groupBox, bounds: Rect(top: 0, left: 0, bottom: 100, right: 100)))
        let button = ControlModel(address: 71, window: 7, control: Control(kind: .button, bounds: Rect(top: 10, left: 10, bottom: 30, right: 60)))
        registry.add(box)
        registry.add(button)
        try list.embed(button.control, in: box.control)
        #expect(registry.underMouse(at: Point(v: 20, h: 20), in: 7)?.model === button)
        #expect(registry.underMouse(at: Point(v: 20, h: 20), in: 7)?.part == 10)
        #expect(registry.underMouse(at: Point(v: 80, h: 80), in: 7)?.model === box)
        #expect(registry.underMouse(at: Point(v: 80, h: 80), in: 7)?.part == 0)
        #expect(registry.underMouse(at: Point(v: 150, h: 150), in: 7) == nil)
        button.control.deactivate()
        #expect(registry.find(at: Point(v: 20, h: 20), in: 7) == nil)
        #expect(registry.underMouse(at: Point(v: 20, h: 20), in: 7)?.model === button)
        button.control.hide()
        #expect(registry.underMouse(at: Point(v: 20, h: 20), in: 7)?.model === box)
        #expect(!registry.tracksDragsAutomatically(7))
        registry.setTracksDragsAutomatically(true, for: 7)
        #expect(registry.tracksDragsAutomatically(7) && !registry.tracksDragsAutomatically(8))
        registry.setTracksDragsAutomatically(false, for: 7)
        #expect(!registry.tracksDragsAutomatically(7))
    }

    @Test func featuresAndPartShapes() {
        func made(_ kind: ControlKind) -> ControlModel {
            ControlModel(address: 1, window: 1, control: Control(kind: kind, bounds: Rect(top: 10, left: 10, bottom: 26, right: 210)))
        }
        #expect(made(.button).features == 1 << 17)
        #expect(made(.groupBox).features == (1 << 17) | (1 << 6) | (1 << 1))
        #expect(made(.radioButton).features == (1 << 17) | (1 << 11))
        #expect(made(.scrollBar).features == (1 << 17) | (1 << 10))
        #expect(made(.staticText).features == (1 << 17) | (1 << 6))
        let button = made(.button)
        #expect(button.rect(ofPart: -1) == button.control.bounds && button.rect(ofPart: -2) == button.control.bounds)
        #expect(button.rect(ofPart: 10) == button.control.bounds)
        #expect(button.rect(ofPart: 0) == nil && button.rect(ofPart: 129) == nil)
        let bar = made(.scrollBar)
        bar.control.maximum = 100
        let up = bar.rect(ofPart: 20), thumb = bar.rect(ofPart: 129)
        #expect(up != nil && thumb != nil && up != thumb)
        let tabs = made(.tabs(direction: 0, isSmall: false))
        tabs.control.tabs = [Control.Tab(title: [65]), Control.Tab(title: [66])]
        #expect(tabs.rect(ofPart: 2) == tabs.control.tabRects[1] && tabs.rect(ofPart: 3) == nil)
    }

    @Test func sixteenBitValuesArePinned() {
        #expect(ControlModel.short(70_000) == Int16.max)
        #expect(ControlModel.short(-70_000) == Int16.min)
        #expect(ControlModel.short(12) == 12)
    }
}
