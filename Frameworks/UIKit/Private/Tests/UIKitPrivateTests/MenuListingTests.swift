import Testing
@testable import UIKitPrivate

@Suite struct MenuListingTests {
    private func text(_ sections: [MenuSection<String>]) -> [String] {
        sections.map { section in
            let lines = section.lines.map { line -> String in
                switch line {
                case .row(let element): return element
                case .strip(let elements, let size): return "\(size)(\(elements.joined(separator: " ")))"
                case .palette(let elements): return "palette(\(elements.joined(separator: " ")))"
                }
            }
            return section.title + ":" + lines.joined(separator: ",")
        }
    }

    @Test func inlineMenusAreSections() {
        let inline = MenuEntry("inline", kind: .inline(title: "More", size: .large, palette: false, [MenuEntry("c"), MenuEntry("d", isHidden: true)]))
        let empty = MenuEntry("empty", kind: .inline(title: "None", size: .large, palette: false, []))
        let entries = [MenuEntry("a"), MenuEntry("b", isHidden: true), inline, empty, MenuEntry("e")]
        #expect(text(MenuListing.sections(of: entries, title: "Menu")) == ["Menu:a", "More:c", ":e"])
        #expect(text(MenuListing.reversed(MenuListing.sections(of: entries))) == [":e", "More:c", ":a"])
        #expect(MenuListing.sections(of: [empty]).isEmpty)
    }

    @Test func aTitleGoesOverWhatComesFirst() {
        let untitled = MenuEntry("inline", kind: .inline(title: "", size: .large, palette: false, [MenuEntry("a")]))
        #expect(text(MenuListing.sections(of: [untitled, MenuEntry("b")], title: "Menu")) == ["Menu:a", ":b"])
    }

    @Test func smallerElementsStandBesideEachOther() {
        let entries = ["a", "b", "c", "d", "e"].map { MenuEntry($0) }
        #expect(text(MenuListing.sections(of: entries, size: .small)) == [":small(a b c d),small(e)"])
        #expect(text(MenuListing.sections(of: entries, size: .medium)) == [":medium(a b c),medium(d e)"])
        #expect(text(MenuListing.sections(of: entries, size: .small, palette: true)) == [":palette(a b c d e)"])
        #expect(text(MenuListing.reversed(MenuListing.sections(of: entries, size: .medium))) == [":medium(d e),medium(a b c)"])
    }
}
