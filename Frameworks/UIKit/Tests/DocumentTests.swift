import Foundation
import UIKit

// UIDocument reading and writing a file, counting changes and reporting its state, checked against the system's
// Mac Catalyst UIKit (macOS 27.0).

final class TextDocument: UIDocument {
    var text = ""
    var loadedType: String?
    override func load(fromContents contents: Any, ofType typeName: String?) throws {
        loadedType = typeName
        text = String(decoding: contents as? Data ?? Data(), as: UTF8.self)
    }
    override func contents(forType typeName: String) throws -> Any { Data(text.utf8) }
}

/// Notes each step of its reading and writing.
private final class WatchedDocument: UIDocument {
    var text = "", steps: [String] = []
    private let lock = NSLock()
    func note(_ step: String) { lock.withLock { steps.append("\(step) \(documentState.rawValue)\(progress == nil ? "" : " shown")\(Thread.isMainThread ? "" : " aside")") } }
    func take() -> String { lock.withLock { defer { steps = [] }; return steps.joined(separator: ", ") } }
    override func contents(forType typeName: String) throws -> Any { note("contents"); return Data(text.utf8) }
    override func load(fromContents contents: Any, ofType typeName: String?) throws {
        text = String(decoding: contents as? Data ?? Data(), as: UTF8.self)
        note("load")
    }
    override func read(from url: URL) throws { note("read"); try super.read(from: url) }
    override func writeContents(_ contents: Any, to url: URL, for saveOperation: UIDocument.SaveOperation, originalContentsURL: URL?) throws {
        note("write")
        try super.writeContents(contents, to: url, for: saveOperation, originalContentsURL: originalContentsURL)
    }
}

/// Where a document's files are read and written, with the states and the changes of meanwhile; read on Mac Catalyst 27.0.
private func testDocumentFileAccess(in directory: URL) {
    let url = directory.appendingPathComponent("watched.txt"), document = WatchedDocument(fileURL: url)
    var finished: [Bool] = []
    document.text = "one"
    document.save(to: url, for: .forCreating) { finished.append($0) }
    document.text = "two"
    document.updateChangeCount(.done)
    check(document.take() == "contents 1", "the contents are made before the call returns")
    waitForMainQueue()
    let steps = document.take()
    check(steps == "write 17 shown aside" && document.documentState == [] && document.progress == nil, "QUIRK: and written aside, in a state of progress: \(steps)")
    check(finished == [true] && (try? String(contentsOf: url, encoding: .utf8)) == "one" && document.hasUnsavedChanges, "what was changed meanwhile is not saved")
    document.autosave { finished.append($0) }
    waitForMainQueue()
    check(finished == [true, true] && !document.hasUnsavedChanges && document.take() == "contents 0, write 16 shown aside", "until it is")

    let other = WatchedDocument(fileURL: url)
    other.open { finished.append($0) }
    check(other.take().isEmpty || other.documentState == .closed, "opening takes its time")
    waitForMainQueue()
    check(other.text == "two" && other.documentState == [], "and is done")
    _ = other.take()
    other.text = "three"
    other.updateChangeCount(.done)
    other.revert(toContentsOf: url) { finished.append($0) }
    check(other.documentState == .editingDisabled, "QUIRK: nothing is edited while it reverts: \(other.documentState)")
    waitForMainQueue()
    let reverted = other.take()
    check(reverted == "read 8 aside, load 24 shown" && other.text == "two" && !other.hasUnsavedChanges && other.documentState == [], "until the file is read: \(reverted)")
    check(finished == [true, true, true, true], "all told")
}

private func waitForMainQueue() { RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.2)) }

func runDocumentTests() {
    let directory = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent("document-tests-\(getpid())")
    try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    let url = directory.appendingPathComponent("notes file.txt")
    try? FileManager.default.removeItem(at: url)

    let document = TextDocument(fileURL: url)
    check(document.documentState == .closed && document.localizedName.isEmpty, "a new document is closed, with no name yet")
    check(document.fileType == "public.plain-text" && document.savingFileType == "public.plain-text"
          && document.fileNameExtension(forType: "public.plain-text", saveOperation: .forCreating) == "txt",
          "its type comes from the file's extension")
    check(!document.hasUnsavedChanges && document.progress == nil && document.presentedItemURL == url,
          "it has no changes and presents its file")

    var result: Bool?
    document.open { result = $0 }
    check(result == nil, "opening finishes later")
    waitForMainQueue()
    check(result == false && document.documentState == [.closed, .savingError], "a missing file cannot be opened")

    document.text = "hello"
    result = nil
    document.save(to: url, for: .forCreating) { result = $0 }
    waitForMainQueue()
    check(result == true && FileManager.default.fileExists(atPath: url.path) && document.fileModificationDate != nil,
          "saving writes the file")
    check(document.documentState == .savingError && document.localizedName == "notes file",
          "it is open, named, and keeps the earlier error")

    document.updateChangeCount(.done)
    check(document.hasUnsavedChanges, "a change is counted")
    document.updateChangeCount(.undone)
    check(!document.hasUnsavedChanges, "and undone")
    document.updateChangeCount(.done)
    let token = document.changeCountToken(for: .forOverwriting)
    document.updateChangeCount(withToken: token, for: .forOverwriting)
    check(!document.hasUnsavedChanges, "a token from before no change clears the count")

    document.text = "changed"
    document.updateChangeCount(.done)
    result = nil
    document.close { result = $0 }
    waitForMainQueue()
    check(result == true && document.documentState.contains(.closed) && !document.hasUnsavedChanges,
          "closing saves the changes and closes")

    let reopened = TextDocument(fileURL: url)
    result = nil
    reopened.open { result = $0 }
    waitForMainQueue()
    check(result == true && reopened.documentState == [] && reopened.text == "changed"
          && reopened.loadedType == "public.plain-text", "opening reads what was saved")
    reopened.disableEditing()
    check(reopened.documentState == [], "disabling editing does not show in the state")
    reopened.enableEditing()
    check(reopened.description.hasSuffix("documentState: [Normal]") && reopened.description.contains("fileURL: file://"),
          "the description names the file and state")

    let plain = UIDocument(fileURL: url)
    check((try? plain.contents(forType: "public.plain-text")) == nil, "a plain document has no contents")
    testDocumentFileAccess(in: directory)
    try? FileManager.default.removeItem(at: directory)
}
