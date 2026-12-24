import Testing
@testable import UIKitPrivate

/// What a toolbar item takes from a bar button item, as Mac Catalyst 27.0
/// gave it (Frameworks/UIKit/Tests/CatalystToolbarAdditions.m).
@Suite struct ToolbarItemContentTests {
    @Test func aTitleWithAnActionIsLabelAndTitleWithABorder() throws {
        let content = try #require(ToolbarItemContent(title: "Hello", hasImage: false, hasAction: true, systemItem: nil))
        #expect(content.label == "Hello")
        #expect(content.title == "Hello")
        #expect(content.symbolName == nil)
        #expect(content.isBordered)
    }

    @Test func aTitleAloneHasNoBorder() throws {
        let content = try #require(ToolbarItemContent(title: "Bare", hasImage: false, hasAction: false, systemItem: nil))
        #expect(content.label == "Bare")
        #expect(content.title == "Bare")
        #expect(!content.isBordered)
    }

    @Test func anImageLeavesTheTitleEmptyAndGivesABorder() throws {
        let alone = try #require(ToolbarItemContent(title: nil, hasImage: true, hasAction: false, systemItem: nil))
        #expect(alone.label == "")
        #expect(alone.title == "")
        #expect(alone.isBordered)
        let both = try #require(ToolbarItemContent(title: "Both", hasImage: true, hasAction: true, systemItem: nil))
        #expect(both.label == "Both")
        #expect(both.title == "")
        #expect(both.isBordered)
    }

    @Test func aSystemItemDrawnAsASymbolHasItsNameAsLabelOnly() throws {
        let add = try #require(ToolbarItemContent(title: nil, hasImage: false, hasAction: false, systemItem: 4))
        #expect(add.label == "Add")
        #expect(add.title == "")
        #expect(add.symbolName == "plus")
        #expect(add.isBordered)
        let forward = try #require(ToolbarItemContent(title: nil, hasImage: false, hasAction: true, systemItem: 20))
        #expect(forward.label == "Fast Forward")
    }

    @Test func aSystemItemDrawnAsTextHasItsNameAsTitleToo() throws {
        let edit = try #require(ToolbarItemContent(title: nil, hasImage: false, hasAction: true, systemItem: 2))
        #expect(edit.label == "Edit")
        #expect(edit.title == "Edit")
        #expect(edit.symbolName == nil)
        #expect(edit.isBordered)
        let idle = try #require(ToolbarItemContent(title: nil, hasImage: false, hasAction: false, systemItem: 3))
        #expect(idle.label == "Save")
        #expect(!idle.isBordered)
    }

    @Test func aSystemItemKeepsItsNameWhenGivenATitle() throws {
        let edit = try #require(ToolbarItemContent(title: "Mine", hasImage: false, hasAction: true, systemItem: 2))
        #expect(edit.label == "Edit")
        #expect(edit.title == "Edit")
    }

    @Test func spacesGiveNothing() {
        #expect(ToolbarItemContent(title: nil, hasImage: false, hasAction: false, systemItem: 5) == nil)
        #expect(ToolbarItemContent(title: "Space", hasImage: false, hasAction: true, systemItem: 6) == nil)
    }

    @Test func anUnknownSystemItemIsReadByItsTitle() throws {
        let content = try #require(ToolbarItemContent(title: "Other", hasImage: false, hasAction: false, systemItem: 99))
        #expect(content.label == "Other")
        #expect(content.title == "Other")
    }
}
