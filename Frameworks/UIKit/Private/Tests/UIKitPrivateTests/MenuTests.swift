import Testing
@testable import UIKitPrivate

private func menu(_ id: String, _ children: [MenuNode<String>] = []) -> MenuNode<String> {
    MenuNode(element: id, key: .menu(id), children: children)
}

private func action(_ id: String) -> MenuNode<String> {
    MenuNode(element: id, key: .action(id))
}

private func names(_ node: MenuNode<String>) -> String {
    guard let children = node.children else { return node.element }
    return node.element + "(" + children.map(names).joined(separator: " ") + ")"
}

private func sampleTree() -> MenuTree<String> {
    MenuTree(root: menu("root", [
        menu("file", [menu("close", [action("c")])]),
        menu("edit", [action("copy"), MenuNode(element: "cmd", key: .command("paste:", nil))]),
    ]))
}

@Test func menuTreesFindElementsByKey() {
    #expect(sampleTree().path(to: .menu("root")) == [])
    #expect(sampleTree().path(to: .action("c")) == [0, 0, 0])
    #expect(sampleTree().node(for: .command("paste:", nil))?.element == "cmd")
    #expect(sampleTree().node(for: .command("paste:", "x")) == nil)
    #expect(sampleTree().node(for: .menu("nope")) == nil)
}

@Test func menuTreesInsertBesideAndInside() {
    var tree = sampleTree()
    let step1 = tree.insert([menu("view")], after: .menu("edit"))
    #expect(step1)
    let step2 = tree.insert([menu("app")], before: .menu("file"))
    #expect(step2)
    let step3 = tree.insert([action("s")], atStartOfMenu: "close")
    #expect(step3)
    let step4 = tree.insert([action("e")], atEndOfMenu: "close")
    #expect(step4)
    let step5 = tree.insert([menu("x")], after: .menu("root"))
    #expect(!step5)
    let step6 = tree.insert([menu("x")], atEndOfMenu: "nope")
    #expect(!step6)
    #expect(names(tree.root) == "root(app() file(close(s c e)) edit(copy cmd) view())")
}

@Test func menuTreesReplaceAndRemove() {
    var tree = sampleTree()
    let step7 = tree.replace(.action("copy"), with: [action("a"), action("b")])
    #expect(step7)
    let step8 = tree.replaceChildren(ofMenu: "file") { $0.reversed() + [action("z")] }
    #expect(step8)
    let step9 = tree.remove(.command("paste:", nil))
    #expect(step9)
    let step10 = tree.remove(.menu("root"))
    #expect(!step10)
    let step11 = tree.remove(.action("missing"))
    #expect(!step11)
    #expect(names(tree.root) == "root(file(close(c) z) edit(a b))")
    let step12 = tree.replace(.menu("root"), with: [action("a")])
    #expect(!step12)
    let step13 = tree.replace(.menu("root"), with: [menu("other")])
    #expect(step13)
    #expect(names(tree.root) == "other()")
}

@Test func menuIdentifiersAreGenerated() {
    #expect(MenuValues.generatedMenuIdentifier(uuid: "U") == "com.apple.menu.dynamic.U")
}

@Test func modifierNamesFollowTheSystemOrder() {
    #expect(MenuValues.modifierDescription(0) == nil)
    #expect(MenuValues.modifierDescription(1 << 20) == "Cmd")
    #expect(MenuValues.modifierDescription(1 << 17 | 1 << 18 | 1 << 19 | 1 << 20) == "Ctrl-Opt-Shift-Cmd")
    #expect(MenuValues.modifierDescription(1 << 16 | 1 << 21 | 1 << 20) == "AlphaShift-NumPad-Cmd")
    #expect(MenuValues.modifierDescription(1 << 21 | 1 << 17 | 1 << 18 | 1 << 19) == "NumPad-Ctrl-Opt-Shift")
}

@Test func optionNamesFollowTheSystemOrder() {
    #expect(MenuValues.optionDescription(0) == nil)
    #expect(MenuValues.optionDescription(1 | 2) == "(Inline|Destructive)")
    #expect(MenuValues.optionDescription(1 | 2 | 32 | 128) == "(Inline|Destructive|SingleSelection|Palette)")
    #expect(MenuValues.optionDescription(1 << 3) == nil)
}

@Test func attributeNamesFollowTheSystemOrder() {
    #expect(MenuValues.attributeDescription(0) == nil)
    #expect(MenuValues.attributeDescription(1) == "(Disabled)")
    #expect(MenuValues.attributeDescription(15) == "(Disabled|Destructive|Hidden|KeepsMenuPresented)")
    #expect(MenuValues.attributeDescription(1 << 4) == nil)
}

@Test func singleSelectionKeepsTheFirstOn() {
    #expect(MenuValues.singleSelectionStates([1, 1, 0]) == [1, 0, 0])
    #expect(MenuValues.singleSelectionStates([2, 0, 1, 1]) == [2, 0, 1, 0])
    #expect(MenuValues.singleSelectionStates([]) == [])
}
