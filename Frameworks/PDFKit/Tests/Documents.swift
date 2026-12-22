import AppKit
import PDFKit

func testDocuments() {
    let empty = PDFDocument()
    check(empty.pageCount == 0 && empty.page(at: 0) == nil && empty.documentURL == nil && empty.dataRepresentation() == nil, "empty documents")
    check(empty.majorVersion == 0 && empty.accessPermissions.rawValue == 255 && empty.permissionsStatus == .owner && empty.string == "", "empty documents")
    check(!empty.isLocked && !empty.isEncrypted && empty.outlineRoot == nil && empty.documentRef == nil, "empty documents")
    check(PDFDocument(data: Data("no".utf8)) == nil && PDFDocument(url: URL(fileURLWithPath: "/none.pdf")) == nil, "bad files")

    let document = PDFDocument(data: sample)!
    check(document.pageCount == 4 && document.majorVersion == 1 && document.minorVersion == 5 && document.dataRepresentation() == sample, "files")
    let attributes = document.documentAttributes!
    check(attributes["Title"] as? String == "Sample" && attributes["Author"] as? String == "Ann" && attributes["Keywords"] as? [String] == ["one", "two"], "attributes")
    check(attributes["CreationDate"] as? Date == Date(timeIntervalSince1970: 1_577_934_245), "attributes")
    let first = document.page(at: 0)!
    check(first === document.page(at: 0)! && first.document === document && document.index(for: first) == 0, "pages")
    check(document.page(at: 4) == nil && document.index(for: PDFPage()) == NSNotFound, "pages")

    let added = PDFPage()
    document.insert(added, at: 1)
    check(document.pageCount == 5 && added.document === document && document.page(at: 2)!.label == "2", "changing pages")
    document.exchangePage(at: 0, withPageAt: 1)
    check(document.page(at: 0) === added && document.page(at: 1) === first, "changing pages")
    document.exchangePage(at: 0, withPageAt: 9)
    document.removePage(at: 9)
    document.removePage(at: 0)
    check(document.pageCount == 4 && added.document == nil && document.page(at: 0) === first, "changing pages")

    let copy = document.copy() as! PDFDocument
    check(copy.pageCount == 4 && copy.page(at: 0) !== first && copy.page(at: 0)!.document === copy, "copies")
    check(copy.outlineRoot!.child(at: 0)!.destination!.page === copy.page(at: 0), "copies")
    check(copy.page(at: 0)!.annotations.count == 6 && first.annotations.count == 6, "copies")

    final class Chooser: NSObject, PDFDocumentDelegate {
        class Page: PDFPage {}
        class Link: PDFAnnotation {}
        var finds = 0
        func classForPage() -> AnyClass { Page.self }
        func `class`(forAnnotationType annotationType: String) -> AnyClass { annotationType == "Link" ? Link.self : PDFAnnotation.self }
        func documentDidEndDocumentFind(_ notification: Notification) { finds += 1 }
    }
    let chooser = Chooser(), chosen = PDFDocument(data: sample)!
    chosen.delegate = chooser
    check(chosen.pageClass == Chooser.Page.self && chosen.page(at: 0) is Chooser.Page && chosen.page(at: 0)!.annotations[0] is Chooser.Link, "the delegate's classes")

    let listener = Listener(chosen, [.PDFDocumentDidBeginFind, .PDFDocumentDidBeginPageFind, .PDFDocumentDidEndFind])
    chosen.beginFindString("a", withOptions: [])
    check(chosen.isFinding && listener.names.count == 1, "finding")
    RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.05))
    check(!chosen.isFinding && listener.take().count == 6 && chooser.finds == 1 && chosen.findString("a", withOptions: []).isEmpty, "finding")
}

func testPages() {
    let page = PDFPage()
    check(page.bounds(for: .cropBox) == CGRect(x: 0, y: 0, width: 612, height: 792) && page.label == nil && page.pageRef == nil && page.string == nil, "new pages")
    page.setBounds(CGRect(x: 1, y: 2, width: 3, height: 4), for: .cropBox)
    check(page.bounds(for: .cropBox).width == 3 && page.bounds(for: .mediaBox).width == 612, "boxes")
    for (angle, result) in [(-90, 270), (450, 90), (45, 90), (0, 0)] {
        page.rotation = angle
        check(page.rotation == result, "rotation")
    }
    let document = PDFDocument(data: sample)!
    let plain = document.page(at: 1)!, cropped = document.page(at: 2)!, turned = document.page(at: 3)!
    check(turned.rotation == 90 && turned.bounds(for: .mediaBox) == CGRect(x: 0, y: 0, width: 200, height: 300), "rotation")
    check(turned.transform(for: .mediaBox) == CGAffineTransform(a: 0, b: -1, c: 1, d: 0, tx: 0, ty: 200), "transforms")
    check(cropped.transform(for: .cropBox) == CGAffineTransform(translationX: -40, y: -40), "transforms")

    // The rectangle is at (20, 30) and has a size of 60 by 40.
    var canvas = Canvas(300, 300)
    plain.draw(with: .mediaBox, to: canvas.context)
    check(canvas.isRed(21, 31) && canvas.isRed(78, 68) && canvas.isEmpty(18, 31) && canvas.isEmpty(82, 68), "drawing")
    canvas = Canvas(300, 300)
    turned.draw(with: .mediaBox, to: canvas.context)
    check(canvas.isRed(31, 121) && canvas.isRed(68, 178) && canvas.isEmpty(31, 118) && canvas.isEmpty(72, 150), "drawing turned pages")
    canvas = Canvas(300, 300)
    cropped.draw(with: .cropBox, to: canvas.context)
    check(canvas.isRed(1, 1) && canvas.isRed(38, 28) && canvas.isEmpty(42, 10), "drawing a box")

    check(plain.thumbnail(of: CGSize(width: 50, height: 50), for: .mediaBox).size == CGSize(width: 33, height: 50), "thumbnails")
    check(plain.thumbnail(of: CGSize(width: 1000, height: 1000), for: .mediaBox).size == CGSize(width: 666, height: 1000), "thumbnails")
    check(turned.thumbnail(of: CGSize(width: 60, height: 60), for: .mediaBox).size == CGSize(width: 60, height: 40), "thumbnails")

    let red = NSImage(size: CGSize(width: 40, height: 20), flipped: false) { NSColor.red.setFill(); $0.fill(); return true }
    let picture = PDFPage(image: red)!
    check(picture.bounds(for: .mediaBox) == CGRect(x: 0, y: 0, width: 40, height: 20), "pages of pictures")
    let large = PDFPage(image: red, options: [.mediaBox: NSValue(rect: CGRect(x: 0, y: 0, width: 80, height: 80)), .rotation: 90])!
    check(large.rotation == 0 && PDFPage(image: red, options: [.rotation: 90])!.bounds(for: .mediaBox) == CGRect(x: 0, y: 0, width: 20, height: 40), "pages of pictures")
    canvas = Canvas(80, 80)
    large.draw(with: .mediaBox, to: canvas.context)
    check(canvas.isRed(40, 40) && canvas.isRed(40, 58) && canvas.isEmpty(55, 40), "pages of pictures")
}

func testReading() {
    let document = PDFDocument(data: sample)!, page = document.page(at: 0)!
    let annotations = page.annotations
    check(annotations.map { $0.type ?? "" } == ["Link", "Link", "Widget", "Widget", "Highlight", "Widget"], "annotations")
    check(annotations.allSatisfy { $0.page === page } && annotations[0] is PDFAnnotationLink && annotations[2] is PDFAnnotationTextWidget, "annotations")
    let place = annotations[0].destination!
    check(place.page === document.page(at: 1) && place.point == CGPoint(x: 10, y: 250) && place.zoom == kPDFDestinationUnspecifiedValue, "named destinations")
    check(annotations[0].border!.lineWidth == 0 && annotations[0].action is PDFActionGoTo, "links")
    check(annotations[1].url == URL(string: "https://example.com/a") && annotations[1].action!.type == "URI" && annotations[1].destination == nil, "links")
    let text = annotations[2]
    check(text.fieldName == "name" && text.widgetStringValue == "Ann" && text.widgetDefaultStringValue == "none" && text.isMultiline, "text fields")
    check(text.font!.pointSize == 9 && text.fontColor!.redComponent == 1 && text.isActivatableTextField, "text fields")
    let box = annotations[3]
    check(box.widgetControlType == .checkBoxControl && box.buttonWidgetState == .onState && box.caption == "4" && box.backgroundColor!.greenComponent == 1, "buttons")
    check(annotations[4].quadrilateralPoints!.map(\.pointValue).first == CGPoint(x: 0, y: 20) && annotations[4].contents == "note", "marks")
    let choice = annotations[5]
    check(choice.choices! == ["Apple", "Pear"] && choice.values! == ["a", "b"] && choice.widgetStringValue == "b" && !choice.isListChoice, "choices")

    let outline = document.outlineRoot!
    check(outline.numberOfChildren == 2 && outline.child(at: 0)!.label == "One" && outline.child(at: 1)!.index == 1, "outlines")
    check(outline.child(at: 0)!.destination!.page === page && (outline.child(at: 1)!.action as? PDFActionURL)?.url?.host == "example.com", "outlines")
    check(outline.child(at: 1)!.parent === outline && outline.document === document, "outlines")
}

func testWriting() {
    let document = PDFDocument(data: sample)!
    document.documentAttributes = [PDFDocumentAttribute.titleAttribute: "New"]
    let square = PDFAnnotation(bounds: CGRect(x: 150, y: 150, width: 20, height: 20), forType: .square, withProperties: nil)
    square.interiorColor = .red
    square.color = .red
    document.page(at: 0)!.addAnnotation(square)
    let nowhere = PDFOutline()
    nowhere.label = "Three"
    document.outlineRoot!.child(at: 1)!.insertChild(nowhere, at: 0)
    let listener = Listener(document, [.PDFDocumentDidBeginWrite, .PDFDocumentDidBeginPageWrite, .PDFDocumentDidEndPageWrite, .PDFDocumentDidEndWrite])
    let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".pdf")
    defer { try? FileManager.default.removeItem(at: url) }
    check(document.write(to: url) && listener.names.count == 10 && listener.names.first == Notification.Name.PDFDocumentDidBeginWrite.rawValue, "writing")

    let written = PDFDocument(url: url)!
    check(written.pageCount == 4 && written.documentURL == url && written.documentAttributes!["Title"] as? String == "New", "writing")
    let outline = written.outlineRoot!
    check(outline.numberOfChildren == 2 && outline.child(at: 0)!.label == "One" && outline.child(at: 0)!.destination!.page === written.page(at: 0), "writing outlines")
    let inner = outline.child(at: 1)!.child(at: 0)!
    check(inner.label == "Three" && inner.destination!.page === written.page(at: 0) && (outline.child(at: 1)!.action as? PDFActionURL)?.url?.host == "example.com", "writing outlines")
    let links = written.page(at: 0)!.annotations.filter { $0.type == "Link" }
    check(links.count == 2 && links.contains { $0.url == URL(string: "https://example.com/a") }, "writing links")
    check(links.contains { $0.destination?.page === written.page(at: 1) }, "writing links")
    var canvas = Canvas(300, 300)
    written.page(at: 0)!.draw(with: .mediaBox, to: canvas.context)
    check(canvas.isRed(160, 160) && canvas.isRed(40, 40) && !canvas.isRed(120, 110), "writing annotations")
    // A page that was turned is upright in the new file.
    let turned = written.page(at: 3)!
    canvas = Canvas(300, 300)
    turned.draw(with: .mediaBox, to: canvas.context)
    check(turned.bounds(for: .mediaBox) == CGRect(x: 0, y: 0, width: 300, height: 200) && canvas.isRed(31, 121) && canvas.isEmpty(31, 118), "writing turned pages")

    let secret = document.dataRepresentation(options: [PDFDocumentWriteOption.userPasswordOption: "user", PDFDocumentWriteOption.ownerPasswordOption: "owner"])!
    let locked = PDFDocument(data: secret)!
    check(locked.isLocked && locked.isEncrypted && locked.pageCount == 4 && locked.outlineRoot == nil && locked.permissionsStatus == .none, "passwords")
    let unlocked = Listener(locked, [.PDFDocumentDidUnlock])
    check(!locked.unlock(withPassword: "other") && locked.unlock(withPassword: "owner") && unlocked.names.count == 1, "passwords")
    check(!locked.isLocked && locked.pageCount == 4 && locked.permissionsStatus == .owner, "passwords")

    let single = PDFDocument(data: document.page(at: 1)!.dataRepresentation!)!
    check(single.pageCount == 1, "writing a page")
    check(document.printOperation(for: NSPrintInfo(), scalingMode: .pageScaleToFit, autoRotate: true)!.view!.frame.height == NSPrintInfo().paperSize.height * 4, "printing")
    check(PDFDocument().printOperation(for: nil, scalingMode: .pageScaleNone, autoRotate: false) == nil, "printing")
}
