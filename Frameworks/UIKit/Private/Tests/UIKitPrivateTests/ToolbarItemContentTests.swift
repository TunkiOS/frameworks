import Testing
@testable import UIKitPrivate

/// What a toolbar item takes from a bar button item, as Mac Catalyst 27.0
/// gave it (Frameworks/UIKit/Tests/CatalystToolbarAdditions.m).
@Suite struct ToolbarItemContentTests {
    private func content(title: String? = nil, image: Bool = false, action: Bool = false, menu: Bool = false, system: Int? = nil) -> ToolbarItemContent? {
        ToolbarItemContent(title: title, hasImage: image, hasAction: action, hasMenu: menu, systemItem: system)
    }

    @Test func aTitleWithAnActionIsLabelAndTitleWithABorder() throws {
        let content = try #require(content(title: "Hello", action: true))
        #expect(content.label == "Hello")
        #expect(content.title == "Hello")
        #expect(content.picture == .none)
        #expect(content.isBordered)
    }

    @Test func aTitleAloneHasNoBorder() throws {
        let content = try #require(content(title: "Bare"))
        #expect(content.label == "Bare")
        #expect(content.title == "Bare")
        #expect(content.picture == .none)
        #expect(!content.isBordered)
        let space = try #require(self.content(title: " "))
        #expect(space.title == " " && space.picture == .none && !space.isBordered)
    }

    @Test func anImageLeavesTheTitleEmptyAndGivesABorder() throws {
        let alone = try #require(content(image: true))
        #expect(alone.label == "")
        #expect(alone.title == "")
        #expect(alone.picture == .own)
        #expect(alone.isBordered)
        let both = try #require(content(title: "Both", image: true, action: true))
        #expect(both.label == "Both")
        #expect(both.title == "")
        #expect(both.isBordered)
    }

    @Test func aMenuGivesABorder() throws {
        let titled = try #require(content(title: "More", menu: true))
        #expect(titled.title == "More" && titled.picture == .none && titled.isBordered)
        let pictured = try #require(content(image: true, menu: true))
        #expect(pictured.picture == .own && pictured.isBordered)
        let text = try #require(content(menu: true, system: 2))
        #expect(text.title == "Edit" && text.isBordered)
    }

    @Test func anItemWithNothingToShowHasABlankPictureAndABorder() throws {
        for title in [nil, ""] as [String?] {
            let empty = try #require(content(title: title))
            #expect(empty.label == "" && empty.title == "")
            #expect(empty.picture == .blank)
            #expect(empty.isBordered)
        }
        // An action or a menu is something to show a border for, with no picture.
        let acting = try #require(content(title: "", action: true))
        #expect(acting.picture == .none && acting.isBordered)
        let opening = try #require(content(menu: true))
        #expect(opening.picture == .none && opening.isBordered)
    }

    @Test func aSystemItemDrawnAsASymbolHasItsNameAsLabelOnly() throws {
        let add = try #require(content(system: 4))
        #expect(add.label == "Add")
        #expect(add.title == "")
        #expect(add.picture == .symbol("plus"))
        #expect(add.isBordered)
        let forward = try #require(content(action: true, system: 20))
        #expect(forward.label == "Fast Forward")
    }

    @Test func aSystemItemDrawnAsTextHasItsNameAsTitleToo() throws {
        let edit = try #require(content(action: true, system: 2))
        #expect(edit.label == "Edit")
        #expect(edit.title == "Edit")
        #expect(edit.picture == .none)
        #expect(edit.isBordered)
        let idle = try #require(content(system: 3))
        #expect(idle.label == "Save")
        #expect(!idle.isBordered)
    }

    @Test func aSystemItemKeepsItsNameAndPictureWhateverItIsGiven() throws {
        let edit = try #require(content(title: "Mine", image: true, system: 2))
        #expect(edit.label == "Edit")
        #expect(edit.title == "Edit")
        #expect(edit.picture == .none)
        #expect(!edit.isBordered)
        let add = try #require(content(title: "Mine", image: true, system: 4))
        #expect(add.label == "Add" && add.title == "" && add.picture == .symbol("plus"))
    }

    @Test func theSystemItemsHaveTheNamesAndSymbolsObserved() throws {
        let observed: [Int: (String, String?)] = [
            0: ("Done", "checkmark"), 1: ("Cancel", "xmark"), 2: ("Edit", nil), 3: ("Save", nil), 4: ("Add", "plus"),
            7: ("Compose", "square.and.pencil"), 8: ("Reply", "arrowshape.turn.up.backward"), 9: ("Action", "square.and.arrow.up"),
            10: ("Organize", "folder"), 11: ("Bookmarks", "book"), 12: ("Search", "magnifyingglass"), 13: ("Refresh", "arrow.clockwise"),
            14: ("Stop", "stop.fill"), 15: ("Camera", "camera"), 16: ("Trash", "trash"), 17: ("Play", "play.fill"),
            18: ("Pause", "pause.fill"), 19: ("Rewind", "backward.fill"), 20: ("Fast Forward", "forward.fill"),
            21: ("Undo", "arrow.uturn.backward"), 22: ("Redo", "arrow.uturn.forward"), 24: ("Close", "xmark"),
            25: ("Writing Tools", "apple.writing.tools"),
        ]
        for raw in -1...27 {
            let made = content(system: raw)
            guard let (name, symbol) = observed[raw] else {
                #expect(made == nil, "system item \(raw) gives no toolbar item")
                continue
            }
            let content = try #require(made)
            #expect(content.label == name)
            #expect(content.picture == symbol.map(ToolbarItemContent.Picture.symbol) ?? .none)
            #expect(content.title == (symbol == nil ? name : ""))
            #expect(content.isBordered == (symbol != nil))
        }
    }

    @Test func spacesThePageCurlAndUnknownSystemItemsGiveNothing() {
        #expect(content(system: 5) == nil)
        #expect(content(title: "Space", action: true, system: 6) == nil)
        #expect(content(system: 23) == nil)
        #expect(content(title: "Other", system: 99) == nil)
        #expect(content(system: -1) == nil)
    }
}
