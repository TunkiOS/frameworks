import GraphiteEvents
import GraphiteViews
import Testing
@testable import HIToolboxPrivate

// What HIToolbar.h says toolbars and their items keep.

@Suite struct ToolbarModelTests {

    private func item(_ address: UInt, _ identifier: String, _ attributes: UInt32 = 0) -> ToolbarItemModel {
        let made = ToolbarItemModel(address: address)
        _ = made.initialize(identifier: identifier, attributes: attributes)
        return made
    }

    private func toolbar() throws -> ToolbarModel {
        try #require(ToolbarModel(address: 1, identifier: "com.example.toolbar", attributes: 2))
    }

    @Test func attributes() throws {
        #expect(ToolbarModel(address: 1, identifier: "a", attributes: 4) == nil)
        let toolbar = try toolbar()
        #expect(toolbar.change(set: 1, clear: 2) && toolbar.attributes == 1)
        #expect(!toolbar.change(set: 4, clear: 1) && toolbar.attributes == 1)
    }

    @Test func anItemIsInitializedOnce() {
        let made = ToolbarItemModel(address: 5)
        #expect(!made.initialize(identifier: "a", attributes: 256) && made.identifier == nil)
        #expect(made.initialize(identifier: "a", attributes: 65) && made.state.attributes == [.allowsDuplicates, .disabled])
        #expect(!made.initialize(identifier: "b", attributes: 0) && made.identifier == "a")
    }

    @Test func itemsGoWhereTheyArePut() throws {
        let toolbar = try toolbar(), a = item(10, "a"), b = item(11, "b"), c = item(12, "c")
        #expect(toolbar.needsDefaultItems)
        #expect(toolbar.insert(a, at: 0) && toolbar.insert(b, at: 1) && toolbar.insert(c, at: 1))
        #expect(toolbar.items.map(\.address) == [10, 12, 11] && a.toolbar === toolbar && !toolbar.needsDefaultItems)
        #expect(!toolbar.insert(item(13, "d"), at: 4) && !toolbar.insert(item(13, "d"), at: -1))
        #expect(toolbar.removeItem(at: 3) == nil && toolbar.removeItem(at: 1) === c && c.toolbar == nil)
    }

    @Test func oneOfAKindUnlessAllowed() throws {
        let toolbar = try toolbar()
        #expect(toolbar.insert(item(10, "a"), at: 0) && !toolbar.insert(item(11, "a"), at: 1))
        #expect(toolbar.insert(item(12, "s", 1), at: 1) && toolbar.insert(item(13, "s", 1), at: 2))
        // One item is in one place, and has to be initialized.
        #expect(!toolbar.insert(toolbar.items[1], at: 0) && !toolbar.accepts(ToolbarItemModel(address: 14)))
    }

    @Test func eachWindowHasASelectedItem() throws {
        let toolbar = try toolbar(), a = item(10, "a"), b = item(11, "b")
        _ = toolbar.insert(a, at: 0)
        _ = toolbar.insert(b, at: 1)
        #expect(toolbar.selectedItem(in: 7) == nil)
        a.state.change(set: .selected, clear: [])
        b.state.change(set: .selected, clear: [], inherit: [], in: 7)
        a.state.change(set: [], clear: .selected, inherit: [], in: 7)
        #expect(toolbar.selectedItem(in: 7) === b && toolbar.selectedItem(in: 8) === a)
    }

    @Test func standardItems() {
        let print = StandardToolbarItem(identifier: "com.apple.hitoolbox.toolbar.print")
        #expect(print?.commandID == 0x7072_6E74 && print?.attributes == [])
        let separator = StandardToolbarItem(identifier: "com.apple.hitoolbox.toolbar.separator")
        #expect(separator?.attributes == [.isSeparator, .allowsDuplicates] && separator?.commandID == 0)
        #expect(StandardToolbarItem(identifier: "com.apple.hitoolbox.toolbar.other") == nil && StandardToolbarItem(identifier: "print") == nil)
    }

    @Test func clicksInTheToolbarButton() {
        #expect(ToolbarCommand(clickWithModifiers: 0) == .toggle && ToolbarCommand(clickWithModifiers: 0x800) == .toggleAll)
        #expect(ToolbarCommand(clickWithModifiers: 0x100) == .smaller && ToolbarCommand(clickWithModifiers: 0x300) == .larger)
        #expect(ToolbarCommand(rawValue: 0x7462_7368) == .show)
        #expect(WindowClick.event(forPart: 13) == WindowClick.toolbarButton)
    }

    @Test func whatGoesIsForgotten() throws {
        let registry = ToolbarRegistry(), toolbar = try toolbar(), a = item(10, "a")
        registry.add(toolbar)
        registry.add(a)
        registry.add(ToolbarItemModel(address: 11))
        #expect(registry.item(at: 10) === a && registry.item(at: 11) == nil && registry.newItem(at: 11) != nil && registry.newItem(at: 10) == nil)
        a.image = 20
        a.menu = 21
        a.state.change(set: .selected, clear: [], inherit: [], in: 7)
        registry.forget(window: 7)
        #expect(a.state.overridden(in: 7) == [])
        _ = toolbar.insert(a, at: 0)
        toolbar.delegate = 30
        #expect(registry.remove(1) == [10, 30] && a.toolbar == nil && registry.toolbar(at: 1) == nil)
        #expect(registry.remove(10) == [20, 21] && registry.remove(10) == [])
    }
}
