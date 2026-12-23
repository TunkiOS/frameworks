import AppKit
import PDFKit
import QuickLookUI

func check(_ condition: Bool, _ name: String, line: Int = #line) {
    precondition(condition, "\(name), line \(line)")
}

@MainActor final class Source: NSObject, @preconcurrency QLPreviewPanelDataSource, NSApplicationDelegate {
    var items: [URL] = [], accepts = true, calls: [String] = []
    func numberOfPreviewItems(in panel: QLPreviewPanel!) -> Int { items.count }
    func previewPanel(_ panel: QLPreviewPanel!, previewItemAt index: Int) -> (any QLPreviewItem)! { items[index] as NSURL }
    override func acceptsPreviewPanelControl(_ panel: QLPreviewPanel!) -> Bool { accepts }
    override func beginPreviewPanelControl(_ panel: QLPreviewPanel!) {
        calls.append("begin")
        panel.dataSource = self
    }
    override func endPreviewPanelControl(_ panel: QLPreviewPanel!) { calls.append("end") }
}

@MainActor func run() throws {
    let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    defer { try? FileManager.default.removeItem(at: folder) }
    func write(_ name: String, _ data: Data) throws -> URL {
        let url = folder.appendingPathComponent(name)
        try data.write(to: url)
        return url
    }
    let text = try write("a.txt", Data("Hello".utf8)), other = try write("b.unknownkind", Data([1, 2, 3])), broken = try write("c.png", Data("no".utf8))
    let bitmap = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: 40, pixelsHigh: 20, bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                                  colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    let picture = try write("d.png", bitmap.representation(using: .png, properties: [:])!)
    let pages = NSMutableData()
    var box = CGRect(x: 0, y: 0, width: 100, height: 100)
    let context = CGContext(consumer: CGDataConsumer(data: pages)!, mediaBox: &box, nil)!
    context.beginPDFPage(nil)
    context.endPDFPage()
    context.closePDF()
    let document = try write("e.pdf", pages as Data)

    // Views.
    let view = QLPreviewView(frame: CGRect(x: 0, y: 0, width: 300, height: 200), style: .normal)!
    check(view.previewItem == nil && view.shouldCloseWithWindow && !view.autostarts && view.displayState == nil, "new views")
    func shown<View: NSView>(_ url: URL, _ type: View.Type) -> View? {
        view.previewItem = url as NSURL
        return view.subviews.last as? View
    }
    check((shown(text, NSScrollView.self)?.documentView as? NSTextView)?.string == "Hello", "text")
    check(shown(picture, NSImageView.self)?.image?.size == CGSize(width: 40, height: 20), "pictures")
    check(shown(document, PDFView.self)?.document?.pageCount == 1, "documents")
    for url in [other, broken, folder.appendingPathComponent("none")] {
        let labels = shown(url, NSView.self)!.subviews[0].subviews.compactMap { ($0 as? NSTextField)?.stringValue }
        check(labels.count == 1 && labels[0].contains(url.lastPathComponent.prefix(1)), "icons")
    }
    check(view.subviews.count == 1, "one at a time")
    view.close()
    check(view.previewItem == nil && view.subviews.isEmpty, "closing")

    // The panel.
    check(!QLPreviewPanel.sharedPreviewPanelExists(), "the shared panel")
    let panel = QLPreviewPanel.shared()!
    check(QLPreviewPanel.sharedPreviewPanelExists() && QLPreviewPanel.shared() === panel && !panel.isVisible && !panel.isInFullScreenMode, "the shared panel")
    check(panel.currentPreviewItemIndex == 0 && panel.currentPreviewItem == nil && panel.currentController == nil && panel.canBecomeKey, "the shared panel")
    let source = Source()
    source.items = [text, other, picture]
    NSApplication.shared.delegate = source
    panel.updateController()
    check(source.calls == ["begin"] && panel.currentController as? Source === source, "control")
    check(panel.currentPreviewItem?.previewItemURL == text && panel.title.hasPrefix("a"), "control")
    panel.updateController()
    check(source.calls == ["begin"], "control")

    panel.currentPreviewItemIndex = 2
    check(panel.currentPreviewItem?.previewItemURL == picture, "choosing")
    panel.currentPreviewItemIndex = 9
    check(panel.currentPreviewItemIndex == 9 && panel.currentPreviewItem == nil, "choosing")
    panel.currentPreviewItemIndex = 2
    source.items = [other]
    panel.reloadData()
    check(panel.currentPreviewItemIndex == 0 && panel.currentPreviewItem?.previewItemURL == other, "choosing")

    source.items = [text, other]
    panel.reloadData()
    func press(_ key: Int) {
        let characters = String(UnicodeScalar(UInt32(key))!)
        panel.keyDown(with: NSEvent.keyEvent(with: .keyDown, location: .zero, modifierFlags: [], timestamp: 0, windowNumber: 0, context: nil, characters: characters,
                                             charactersIgnoringModifiers: characters, isARepeat: false, keyCode: 0)!)
    }
    press(NSRightArrowFunctionKey)
    check(panel.currentPreviewItemIndex == 1, "keys")
    press(NSRightArrowFunctionKey)
    check(panel.currentPreviewItemIndex == 0, "keys")
    press(0x20)
    check(source.calls == ["begin", "end"] && panel.dataSource == nil && panel.currentController == nil && panel.currentPreviewItem == nil, "closing the panel")
    source.accepts = false
    panel.updateController()
    check(panel.currentController == nil, "control")

    // What no header declares, as observed on macOS 27.0.1.
    let messageSend = dlsym(UnsafeMutableRawPointer(bitPattern: -2), "objc_msgSend")!
    typealias Get = @convention(c) (AnyObject, Selector) -> Bool
    typealias Set = @convention(c) (AnyObject, Selector, Bool) -> Void
    typealias Do = @convention(c) (AnyObject, Selector) -> Void
    check(unsafeBitCast(messageSend, to: Get.self)(QLPreviewPanel.self, Selector(("sharedPreviewPanelIsControlledByApplication"))), "who controls the panel")
    let another = (QLPreviewPanel.self as AnyObject).perform(Selector(("newPreviewPanel")))!.takeRetainedValue() as! QLPreviewPanel
    check(another !== panel && QLPreviewPanel.shared() === panel, "another panel")
    check(another.value(forKey: "forcedContentTypeUTI") == nil, "a forced type")
    another.setValue("public.plain-text", forKey: "forcedContentTypeUTI")
    check(another.value(forKey: "forcedContentTypeUTI") as? String == "public.plain-text", "a forced type")
    another.dataSource = source
    unsafeBitCast(messageSend, to: Set.self)(another, Selector(("reloadDataPreservingDisplayState:")), true)
    check(another.currentPreviewItem?.previewItemURL == text, "reloading")
    unsafeBitCast(messageSend, to: Do.self)(another, Selector(("closePanel")))
    check(another.currentPreviewItem == nil && !another.isVisible, "closing another panel")

    // Replies.
    let reply = QLPreviewReply(fileURL: text)
    check(reply.__stringEncoding == String.Encoding.utf8.rawValue && reply.attachments.isEmpty && reply.title == "", "replies")
    let attachment = QLPreviewReplyAttachment(data: Data([1]), contentType: .png)
    reply.attachments = ["a": attachment]
    check(reply.attachments["a"]?.contentType == .png && attachment.data == Data([1]), "replies")
    let url = text as NSURL
    check(url.previewItemURL == text && !url.responds(to: Selector(("previewItemTitle"))), "files as items")
}
try MainActor.assumeIsolated { try run() }
