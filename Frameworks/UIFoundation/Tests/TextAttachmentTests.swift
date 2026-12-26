import Foundation
import CoreGraphics
import UIFoundation

// Text attachments, as the system's on macOS 27.0.1 and Mac Catalyst 27.0. What needs a kit's image, cell, view or
// text container is in AppKit's and UIKit's SharedClassTests.

func runTextAttachmentTests() {
    let empty = NSTextAttachment()
    check(empty.contents == nil && empty.fileType == nil && empty.image == nil && empty.fileWrapper == nil && empty.bounds == .zero && empty.lineLayoutPadding == 0, "a new attachment is empty")
    check(empty.allowsTextAttachmentView && empty.usesTextAttachmentView, "QUIRK: it allows and uses a view")
    check(archived(empty).count == 1 && archived(empty)["NSFileWrapper"] is NSNull, "and writes nothing for its file: \(archived(empty))")

    // The file made of the data, and the type and data after a file is set.
    func summary(_ attachment: NSTextAttachment) -> [String?] {
        [attachment.fileType, attachment.contents.map { "\($0.count)" }, attachment.fileWrapper?.regularFileContents.map { "\($0.count)" }, attachment.fileWrapper?.preferredFilename]
    }
    check(summary(NSTextAttachment(data: Data([1]), ofType: nil)) == [nil, "1", nil, nil], "QUIRK: data without a type has no file")
    check(summary(NSTextAttachment(data: Data([1]), ofType: "public.data")) == ["public.data", "1", "1", "Attachment"], "QUIRK: data with a type has a file called Attachment")
    check(summary(NSTextAttachment(data: Data([1]), ofType: "public.png")) == ["public.png", "1", "1", "Attachment.png"], "with the type's extension")
    check(summary(NSTextAttachment(data: nil, ofType: "public.png")) == ["public.png", nil, nil, nil], "a type alone has no file")
    let data = NSTextAttachment(data: Data([1]), ofType: nil)
    data.fileType = "public.data"
    check(summary(data) == ["public.data", "1", "1", "Attachment"], "the file is made once there is a type")
    data.contents = Data([1, 2, 3])
    check(summary(data) == ["public.data", "3", "3", "Attachment"], "and made again of new data")
    data.fileWrapper = FileWrapper(regularFileWithContents: Data([4, 4]))
    check(summary(data) == [nil, nil, "2", nil], "QUIRK: a file without a name takes the place of the data and its type: \(summary(data))")
    data.fileWrapper = nil
    check(summary(data) == [nil, nil, nil, nil], "and nothing the place of the file")
    for (name, type) in [("x.txt", "public.plain-text"), ("a.png", "public.png"), ("noextension", nil)] as [(String, String?)] {
        let file = FileWrapper(regularFileWithContents: Data([1, 2]))
        file.preferredFilename = name
        let attachment = NSTextAttachment()
        attachment.fileWrapper = file
        check(attachment.fileType == type && attachment.fileWrapper === file && attachment.contents == nil, "a file called \(name) is of type \(type ?? "nil"): \(attachment.fileType ?? "nil")")
    }

    // QUIRK: what is set takes the place of what was there, and nil takes away the thing itself.
    let file = FileWrapper(regularFileWithContents: Data([1, 2]))
    file.preferredFilename = "a.txt"
    func ofFile(_ change: (NSTextAttachment) -> Void) -> NSTextAttachment {
        let attachment = NSTextAttachment()
        attachment.fileWrapper = file
        change(attachment)
        return attachment
    }
    let changes: [(String, NSTextAttachment, [String?])] = [
        ("no data", ofFile { $0.contents = nil }, ["public.plain-text", nil, "2", "a.txt"]),
        ("data", ofFile { $0.contents = Data([1, 2, 3]) }, ["public.plain-text", "3", "3", "Attachment.txt"]),
        ("data and then none", ofFile { $0.contents = Data([1, 2, 3]); $0.contents = nil }, ["public.plain-text", nil, nil, nil]),
        ("the type it has", ofFile { $0.fileType = "public.plain-text" }, ["public.plain-text", nil, "2", "a.txt"]),
        ("another type", ofFile { $0.fileType = "public.png" }, ["public.png", nil, nil, nil]),
        ("no type", ofFile { $0.fileType = nil }, [nil, nil, nil, nil]),
    ]
    for (what, attachment, expected) in changes { check(summary(attachment) == expected, "an attachment of a file given \(what): \(summary(attachment))") }
    let kept = NSTextAttachment(data: Data([1]), ofType: "public.png")
    _ = kept.fileWrapper
    kept.fileWrapper = nil
    check(summary(kept) == ["public.png", "1", "1", "Attachment.png"], "QUIRK: the file made of the data is not taken away: \(summary(kept))")

    // The archive.
    let full = NSTextAttachment(data: Data([1, 2]), ofType: "public.data")
    full.bounds = CGRect(x: 1, y: 2, width: 3, height: 4)
    full.lineLayoutPadding = 5
    full.allowsTextAttachmentView = false
    check(!full.usesTextAttachmentView, "an attachment that allows no view uses none")
    let values = archived(full)
    check(Set(values.keys) == ["NS.contents", "NS.fileType", "NS.lineLayoutPadding", "NS.allowsTextAttachmentView", "NSFileWrapper"], "the archive's keys: \(values.keys.sorted())")
    check(values["NS.contents"] as? Data == Data([1, 2]) && values["NS.fileType"] as? String == "public.data" && values["NS.lineLayoutPadding"] as? Double == 5
        && values["NS.allowsTextAttachmentView"] as? Bool == false, "the archive's values: \(values)")
    let read = roundTrip(full)
    check(read?.contents == Data([1, 2]) && read?.fileType == "public.data" && read?.lineLayoutPadding == 5 && read?.allowsTextAttachmentView == false
        && read?.fileWrapper?.regularFileContents == Data([1, 2]), "an attachment reads back")
    check(read?.bounds == .zero, "QUIRK: without its bounds")

    // QUIRK: a file's type is not written, and is read from its name; data and a type are written only together.
    check(Set(archived(ofFile { _ in }).keys) == ["NSFileWrapper"], "the keys of an attachment of a file: \(archived(ofFile { _ in }).keys.sorted())")
    let readFile = roundTrip(ofFile { _ in })
    check(readFile.map(summary) == ["public.plain-text", nil, "2", "a.txt"], "an attachment of a file reads back with its type: \(readFile.map(summary) ?? [])")
    for (what, attachment) in [("data", NSTextAttachment(data: Data([1]), ofType: nil)), ("a type", NSTextAttachment(data: nil, ofType: "public.png"))] {
        check(archived(attachment).count == 1 && archived(attachment)["NSFileWrapper"] is NSNull, "\(what) alone is not written: \(archived(attachment))")
    }

    // The room on a line.
    let line = CGRect(x: 0, y: 0, width: 100, height: 20), square = CGRect(x: 0, y: 0, width: 32, height: 32)
    func room(_ attachment: NSTextAttachment) -> CGRect { attachment.attachmentBounds(forTextContainer: nil, proposedLineFragment: line, glyphPosition: CGPoint(x: 5, y: 6), characterIndex: 0) }
    check(room(empty) == square, "QUIRK: an attachment with nothing to show takes 32 points square: \(room(empty))")
    check(room(NSTextAttachment(data: Data([1]), ofType: "public.plain-text")) == square, "and one of data that is no picture")
    check(room(full) == CGRect(x: 1, y: 2, width: 3, height: 4), "the bounds set are the room taken")

    // The provider classes.
    check(NSTextAttachment.textAttachmentViewProviderClass(forFileType: "com.example.shared-attachment") == nil, "no provider is registered to begin with")
    NSTextAttachment.registerViewProviderClass(NSTextAttachmentViewProvider.self, forFileType: "com.example.shared-attachment")
    check(NSTextAttachment.textAttachmentViewProviderClass(forFileType: "com.example.shared-attachment") == NSTextAttachmentViewProvider.self, "a registered provider is found")
}
