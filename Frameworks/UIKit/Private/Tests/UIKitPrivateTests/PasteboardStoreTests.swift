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
    let first = board.replace(with: [["com.example.y": 1, "public.utf8-plain-text": "x"], ["public.utf8-plain-text": "z"]])
    #expect(board.changeCount == 1)
    #expect(first.added == ["public.utf8-plain-text", "com.example.y"] && first.removed.isEmpty)
    #expect(board.types == ["public.utf8-plain-text", "com.example.y"])
    #expect(board.types(at: nil) == [["public.utf8-plain-text", "com.example.y"], ["public.utf8-plain-text"]])
    #expect(board.types(at: [1, 5]) == [["public.utf8-plain-text"]])
    #expect(board.indexes(withAnyOf: ["com.example.y"]) == [0])
    #expect(board.values(for: "public.utf8-plain-text", at: nil).compactMap { $0 as? String } == ["x", "z"])
    #expect(board.values(for: "public.text", at: [1]).compactMap { $0 as? String } == ["z"])
    #expect(board.firstValue(for: "missing") == nil)
    let second = board.append([["public.url": "u"]])
    #expect(board.items.count == 3 && second.added == ["public.url"] && board.changeCount == 2)
    let third = board.replace(with: [])
    #expect(third.removed.count == 3 && board.changeCount == 3)
}
