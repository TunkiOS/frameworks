import Foundation
import UIKit

// Pasteboards, checked against the system's Mac Catalyst UIKit (macOS 27.0)
// on pasteboards of their own, so nothing the user copied is touched.

func runPasteboardTests() {
    let board = UIPasteboard.withUniqueName()
    check(board.isPersistent && board.changeCount == 0 && board.items.isEmpty && board.types.isEmpty, "a new pasteboard is empty")
    check(board.string == nil && !board.hasStrings && board.strings == [], "it has no strings")

    var notes = 0
    let observer = NotificationCenter.default.addObserver(forName: NSNotification.Name("UIPasteboardChangedNotification"), object: board, queue: nil) { _ in notes += 1 }
    board.string = "hello"
    check(board.changeCount == 1 && notes == 1, "a write changes the count and is posted")
    check(board.types == ["public.utf8-plain-text"], "a string is plain text")
    check(board.data(forPasteboardType: "public.utf8-plain-text") == Data("hello".utf8), "its data is UTF-8")
    check(board.value(forPasteboardType: "public.text") as? String == "hello", "plain text is text")
    check(board.contains(pasteboardTypes: ["public.utf8-plain-text", "public.text"]) && !board.contains(pasteboardTypes: ["public.png"]),
          "it holds text and no image")
    NotificationCenter.default.removeObserver(observer)

    board.strings = ["a", "b"]
    check(board.numberOfItems == 2 && board.string == "a" && board.strings == ["a", "b"], "each string is an item")

    board.url = URL(string: "https://example.com/x")
    check(board.types == ["public.url"] && board.string == "https://example.com/x", "a URL is read back as a string too")
    check(board.data(forPasteboardType: "public.url") == Data("https://example.com/x".utf8), "a URL's data is its text")

    board.color = .red
    check(board.hasColors && board.types == ["com.apple.uikit.color"], "a color has UIKit's color type")

    board.items = [["public.utf8-plain-text": "x", "com.example.y": Data("ab".utf8)], ["public.utf8-plain-text": "z"]]
    check(board.numberOfItems == 2 && board.string == "x", "items are written as given")
    check(board.types == ["public.utf8-plain-text", "com.example.y"], "the types come in order")
    check(board.types(forItemSet: nil) ?? [] == [["public.utf8-plain-text", "com.example.y"], ["public.utf8-plain-text"]], "each item has its types")
    check(board.itemSet(withPasteboardTypes: ["com.example.y"]) == IndexSet([0]), "the items with a type are found")
    check(board.itemSet(withPasteboardTypes: ["none"]) == IndexSet(), "no items have a missing type")
    check(board.contains(pasteboardTypes: ["com.example.y"], inItemSet: nil), "any item with the type counts")
    check((board.values(forPasteboardType: "public.utf8-plain-text", inItemSet: nil) as? [String]) == ["x", "z"], "the values of a type")
    board.items = [["com.example.z": "1"]]
    check(board.value(forPasteboardType: "com.example.z") as? Data == Data("1".utf8), "a string under an unknown type comes back as data")

    board.setValue(NSObject(), forPasteboardType: "com.example.o")
    check(board.numberOfItems == 0, "a value that is no property list empties the pasteboard")
    board.setData(Data("d".utf8), forPasteboardType: "public.utf8-plain-text")
    check(board.numberOfItems == 1 && board.string == "d", "data makes one item")
    board.string = nil
    check(board.numberOfItems == 0, "clearing the string empties the pasteboard")

    let image = UIGraphicsImageRenderer(size: CGSize(width: 2, height: 2)).image { _ in }
    board.image = image
    check(board.hasImages && board.image === image && board.data(forPasteboardType: "public.png") != nil, "an image is written as PNG")

    check(UIPasteboard.general === UIPasteboard.general && UIPasteboard.general.name.rawValue == "com.apple.UIKit.pboard.general",
          "there is one general pasteboard")
    let named = UIPasteboard(name: UIPasteboard.Name("tests.board"), create: false)
    named?.string = "kept"
    check(UIPasteboard(name: UIPasteboard.Name("tests.board"), create: false)?.string == "kept", "a named pasteboard is shared")
    UIPasteboard.remove(withName: UIPasteboard.Name("tests.board"))
    check(UIPasteboard(name: UIPasteboard.Name("tests.board"), create: false)?.string == nil, "removing it forgets its items")
    UIPasteboard.remove(withName: board.name)
}
