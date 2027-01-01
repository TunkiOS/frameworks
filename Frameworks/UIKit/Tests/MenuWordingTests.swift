import UIKit

// What menus with a selection and commands without a key print for themselves, and the order of a size category that is none. Every
// value was recorded with UIKit on Mac Catalyst 27.0.

private func described(_ object: NSObject) -> String { object.description.replacingOccurrences(of: "0x[0-9a-f]{3,}", with: "P", options: .regularExpression) }
private func expect(_ name: String, _ got: String, _ wanted: String) { check(got == wanted, "QUIRK: \(name) is\n\(got)\nand not\n\(wanted)") }

@MainActor func runMenuWordingTests() {
    func menu(_ options: UIMenu.Options, _ states: [UIMenuElement.State], size: UIMenu.ElementSize? = nil, _ more: [UIMenuElement] = []) -> UIMenu {
        let menu = UIMenu(title: "M", identifier: .init("m"), options: options, children: states.enumerated().map { UIAction(title: "\($0.offset)", state: $0.element) { _ in } } + more)
        if let size { menu.preferredElementSize = size }
        return menu
    }
    expect("a menu with an item on", described(menu([], [.on, .off])), "<UIMenu: P; title = M; identifier = m; currentSelection = <NSArray: P>; children = <NSArray: P>>")
    expect("one with a single selection", described(menu(.singleSelection, [.off, .on, .on])), "<UIMenu: P; title = M; identifier = m; options = (SingleSelection); currentSelection = <NSArray: P>; children = <NSArray: P>>")
    expect("one with a single selection and none", described(menu(.singleSelection, [.off, .off])), "<UIMenu: P; title = M; identifier = m; options = (SingleSelection); children = <NSArray: P>>")
    expect("one with one that is mixed", described(menu(.singleSelection, [.mixed])), "<UIMenu: P; title = M; identifier = m; options = (SingleSelection); children = <NSArray: P>>")
    expect("one without items", described(menu(.singleSelection, [])), "<UIMenu: P; title = M; identifier = m; options = (SingleSelection); children = <NSArray: P>>")
    expect("one with a size", described(menu([.singleSelection, .displayInline], [.on], size: .small)), "<UIMenu: P; title = M; identifier = m; options = (Inline|SingleSelection); currentSelection = <NSArray: P>; preferredElementSize = compact; children = <NSArray: P>>")
    expect("one in one with a single selection", described(menu(.singleSelection, [.off], [menu([.displayInline], [.on])])), "<UIMenu: P; title = M; identifier = m; options = (SingleSelection); currentSelection = <NSArray: P>; children = <NSArray: P>>")
    expect("a palette", described(menu(.displayAsPalette, [.on])), "<UIMenu: P; title = M; identifier = m; options = (Palette); currentSelection = <NSArray: P>; children = <NSArray: P>>")
    for (input, flags, wanted) in [("", [], "<UIKeyCommand: P; title = t; action: resignFirstResponder; input: <none>>"), ("", .command, "<UIKeyCommand: P; title = t; action: resignFirstResponder; input: <none>; modifierFlags: Cmd>"), ("a", [], "<UIKeyCommand: P; title = t; action: resignFirstResponder; input: a>"), (" ", [], "<UIKeyCommand: P; title = t; action: resignFirstResponder; input: <space>>")] as [(String, UIKeyModifierFlags, String)] {
        expect("a command for \"\(input)\"", described(UIKeyCommand(title: "t", action: #selector(UIResponder.resignFirstResponder), input: input, modifierFlags: flags)), wanted)
    }
    let sizes: [UIContentSizeCategory] = [.unspecified, .extraSmall, .large, .accessibilityExtraExtraExtraLarge]
    for (size, wanted) in zip(sizes, ["=<<<", ">=<<", ">>=<", ">>>="]) {
        expect("the order of \(size.rawValue)", sizes.map { size < $0 ? "<" : size > $0 ? ">" : "=" }.joined(), wanted)
    }
}
