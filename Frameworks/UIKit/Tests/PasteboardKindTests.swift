import UIKit

// What programs write to a pasteboard and read back: several kinds side by side, kinds of types, values of a program's own
// types. Every value was read on Mac Catalyst 27.0, on pasteboards with names of their own.
@MainActor func runPasteboardKindTests() {
    let board = UIPasteboard.withUniqueName()
    defer { UIPasteboard.remove(withName: board.name) }
    let text = "public.utf8-plain-text", address = URL(string: "http://a.b/c")!
    let image = UIGraphicsImageRenderer(size: CGSize(width: 4, height: 4)).image { _ in
        UIColor.red.setFill()
        UIRectFill(CGRect(x: 0, y: 0, width: 4, height: 4))
    }
    /// The first item's types, the kinds the pasteboard has, and the first text, address, image and color.
    func seen() -> String {
        let has = [board.hasStrings, board.hasURLs, board.hasImages, board.hasColors].map { $0 ? "1" : "0" }.joined()
        let size = board.image.map { "\(Int($0.size.width))" } ?? "-"
        return "\(board.numberOfItems) \(board.types.joined(separator: " ")) \(has) \(board.string ?? "-") \(board.url?.absoluteString ?? "-") \(size) \(board.color != nil)"
    }
    func expect(_ name: String, _ expected: String, _ write: () -> Void) {
        write()
        let got = seen()
        check(got == expected, "\(name) is\n\(got)\nand not\n\(expected)")
    }
    let imageTypes = "com.apple.uikit.image public.heic public.png public.jpeg"
    expect("an address", "1 public.url 1100 http://a.b/c http://a.b/c - false") { board.url = address }
    expect("QUIRK: a string that is an address", "1 public.utf8-plain-text public.url 1100 http://a.b http://a.b - false") { board.string = "http://a.b" }
    expect("a file's address", "1 public.file-url public.url 1100 file:///tmp/x file:///tmp/x - false") { board.url = URL(fileURLWithPath: "/tmp/x") }
    expect("an image", "1 \(imageTypes) 0010 - - 4 false") { board.image = image }
    expect("text and an address", "2 public.utf8-plain-text 1100 a - - false") { board.items = [[text: "a"], ["public.url": address]] }
    check(board.strings == ["a", "http://a.b/c"] && board.urls == [address], "every item's text, and every item's address")
    expect("objects", "4 public.utf8-plain-text 1111 a - - false") { board.setObjects(["a" as NSString, UIColor.red, image, address as NSURL]) }
    check(board.images?.count == 1 && board.colors?.count == 1 && board.urls == [address], "each of the objects is found among all items")
    expect("a color object", "1 com.apple.uikit.color 0001 - - - true") { board.setObjects([UIColor.red]) }
    expect("an image object", "1 \(imageTypes) 0010 - - 4 false") { board.setObjects([image]) }
    expect("data of a PNG", "1 public.png 0010 - - \(Int(image.size.width * image.scale)) false") { board.items = [["public.png": image.pngData()!]] }
    expect("an image as a PNG", "1 public.png 0010 - - \(Int(image.size.width * image.scale)) false") { board.items = [["public.png": image]] }
    expect("plain text of another type", "1 public.plain-text 1000 a - - false") { board.items = [["public.plain-text": "a"]] }
    expect("text that is not plain", "1 public.html 0000 - - - false") { board.items = [["public.html": "a"]] }
    expect("source text", "1 public.swift-source 1000 ab - - false") { board.setData(Data("ab".utf8), forPasteboardType: "public.swift-source") }
    expect("an empty string", "1 public.utf8-plain-text 1000  - - false") { board.string = "" }
    expect("an item without values", "0  0000 - - - false") { board.items = [[:]] }
    expect("a value that cannot be written beside one that can", "1 public.utf8-plain-text 1000 a - - false") { board.items = [[text: "a", "a.b": NSObject()]] }

    for (string, isAddress) in [("mailto:x@y.z", true), ("foo:bar", true), ("tel:123", true), ("note: buy milk", true), ("a http://a.b", false),
                                ("www.a.b", false), (" http://a.b", false), ("http://a.b c", false), ("/tmp/x", false)] {
        board.string = string
        check(board.hasURLs == isAddress, "QUIRK: \(string) is an address: \(!isAddress)")
    }
    board.items = [[text: "http://a.b"]]
    check(board.types == [text], "a string in a dictionary stays a string")

    for value in [5, ["x"], ["k": 1], Date(timeIntervalSince1970: 0)] as [Any] {
        board.setValue(value, forPasteboardType: "a.b")
        check((board.value(forPasteboardType: "a.b") as? Data)?.prefix(6) == Data("bplist".utf8), "QUIRK: \(value) of an unknown type comes back as the data of a list")
    }

    board.items = [[text: "a", "a.b": Data([1])], ["public.url": address], [text: "c"]]
    check(board.contains(pasteboardTypes: ["public.text"]) && board.contains(pasteboardTypes: ["public.data"]), "a kind of the type counts")
    check(board.itemSet(withPasteboardTypes: ["public.text"]) == IndexSet([0, 2]), "and is found in the items")
    check(board.data(forPasteboardType: "public.url") == nil, "data is the first item's")
    board.string = "a"
    check(board.value(forPasteboardType: "public.data") as? Data == Data("a".utf8) && board.value(forPasteboardType: "public.text") as? String == "a", "a value by a wider type")
    board.url = address
    check(board.value(forPasteboardType: text) as? String == "http://a.b/c" && board.data(forPasteboardType: text) == nil, "an address is read as text")

    let provider = NSItemProvider()
    for type in ["z.z", "a.a", text] {
        provider.registerDataRepresentation(forTypeIdentifier: type, visibility: .all) { completion in
            completion(Data("q".utf8), nil)
            return nil
        }
    }
    board.setItemProviders([provider], localOnly: true, expirationDate: nil)
    check(board.types == ["z.z", "a.a", text] && board.itemProviders.first?.registeredTypeIdentifiers == board.types, "a provider's types keep their order")
}
