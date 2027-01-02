import Testing
@testable import UIKitPrivate

// The in-process pasteboard store.

@Test func pasteboardNames() {
    let store = PasteboardStore()
    #expect(!store.contains(named: "a"))
    let board = store.board(named: "a")
    #expect(store.board(named: "a") === board)
    store.remove(named: "a")
    #expect(!store.contains(named: "a"))
    // Observed: asking again answers a pasteboard, a new empty one.
    #expect(store.board(named: "a") !== board)
    #expect(store.uniqueBoard().name != store.uniqueBoard().name)
}

@Test func pasteboardItems() {
    let board = PasteboardStore().board(named: "b")
    #expect(board.changeCount == 0 && board.items.isEmpty && board.types.isEmpty)
    let first = board.replace(with: [PasteboardItem(["com.example.y": 1, "public.utf8-plain-text": "x"]), PasteboardItem(["com.example.w": "z"])])
    #expect(board.changeCount == 1)
    #expect(first.added == ["public.utf8-plain-text", "com.example.y", "com.example.w"] && first.removed.isEmpty)
    // The board's types are those of its first item.
    #expect(board.types == ["public.utf8-plain-text", "com.example.y"])
    #expect(board.items(at: nil).map(\.types) == [["public.utf8-plain-text", "com.example.y"], ["com.example.w"]])
    #expect(board.items(at: [1, 5]).map(\.types) == [["com.example.w"]])
    #expect(board.indexes(withAnyOf: ["com.example.y"]) == [0])
    #expect(board.indexes(withAnyOf: ["public.text"]) == [0])
    #expect(board.indexes(withAnyOf: ["any"], matches: { _, _ in true }) == [0, 1])
    let second = board.append([PasteboardItem(["public.url": "u"])])
    #expect(board.items.count == 3 && second.added == ["public.url"] && board.changeCount == 2)
    let third = board.replace(with: [])
    #expect(third.removed.count == 4 && board.changeCount == 3)
}

@Test func pasteboardItemTypes() {
    let item = PasteboardItem(["b": 1, "a": 2, "public.utf8-plain-text": "x"], order: ["b", "none", "b"])
    #expect(item.types == ["b", "public.utf8-plain-text", "a"])
    #expect(item.type(for: "a") == "a" && item.type(for: "public.text") == "public.utf8-plain-text" && item.type(for: "c") == nil)
    let image = PasteboardItem(["public.jpeg": 1, "com.apple.uikit.image": 1, "public.png": 1, "public.heic": 1])
    #expect(image.types == ["com.apple.uikit.image", "public.heic", "public.png", "public.jpeg"])
}
