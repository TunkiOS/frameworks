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
    try? FileManager.default.removeItem(at: directory)
}
