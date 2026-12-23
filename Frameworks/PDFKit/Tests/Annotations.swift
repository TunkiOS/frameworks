import AppKit
import PDFKit

private let bounds = CGRect(x: 1, y: 2, width: 30, height: 40)
private func make(_ type: PDFAnnotationSubtype) -> PDFAnnotation { PDFAnnotation(bounds: bounds, forType: type, withProperties: nil) }

func testAnnotations() {
    // New annotations.
    let highlight = make(.highlight)
    check(highlight.type == "Highlight" && highlight.description == "Type: '/Highlight', Bounds: (1, 2) [30, 40]", "new annotations")
    for type in [PDFAnnotationSubtype.highlight, .underline, .strikeOut, .freeText] { check(make(type).color.blueComponent == 0 && make(type).color.redComponent == 1, "new annotations") }
    for type in [PDFAnnotationSubtype.line, .text, .square, .circle, .ink, .stamp] { check(make(type).color.whiteComponent == 0 && make(type).userName != nil, "new annotations") }
    for type in [PDFAnnotationSubtype.link, .popup, .widget] { check(make(type).value(forAnnotationKey: .color) == nil && make(type).userName == nil, "new annotations") }
    for type in [PDFAnnotationSubtype.line, .ink, .square, .circle] { check(make(type).border?.lineWidth == 1, "new annotations") }
    check(highlight.border == nil && highlight.shouldDisplay && highlight.shouldPrint, "new annotations")

    // Marks.
    check(highlight.quadrilateralPoints!.map(\.pointValue) == [CGPoint(x: 0, y: 40), CGPoint(x: 30, y: 40), .zero, CGPoint(x: 30, y: 0)], "marks")
    let absolute = { (highlight.value(forAnnotationKey: .quadPoints) as! [NSValue])[0].pointValue }
    check(absolute() == CGPoint(x: 1, y: 42), "marks")
    highlight.bounds.origin.x = 11
    check(absolute() == CGPoint(x: 11, y: 42), "marks")
    highlight.quadrilateralPoints = [NSValue(point: .zero)]
    check(highlight.quadrilateralPoints!.count == 4, "marks")
    highlight.markupType = .underline
    check(highlight.type == "Underline", "marks")

    // Flags and values.
    highlight.shouldDisplay = false
    highlight.shouldPrint = false
    check(highlight.value(forAnnotationKey: .flags) as? Int == 32, "flags")
    check(!highlight.setValue(3, forAnnotationKey: .contents) && highlight.setValue("text", forAnnotationKey: PDFAnnotationKey(rawValue: "Contents")), "values")
    check(highlight.contents == "text", "values")
    highlight.removeValue(forAnnotationKey: .contents)
    check(highlight.contents == nil && highlight.setBoolean(true, forAnnotationKey: .open) && highlight.isOpen, "values")
    check(PDFAnnotation(bounds: bounds, forType: .text, withProperties: ["Contents": "a", "/T": "b"]).userName == "b", "values")

    // Lines.
    let line = PDFAnnotation(bounds: CGRect(x: 5, y: 5, width: 10, height: 10), forType: .line, withProperties: nil)
    check(line.startPoint == CGPoint(x: 0.5, y: 0.5) && line.endPoint == CGPoint(x: 9.5, y: 9.5), "lines")
    check(line.value(forAnnotationKey: .linePoints) as? [Double] == [5.5, 5.5, 14.5, 14.5], "lines")
    line.endLineStyle = .closedArrow
    check(line.value(forAnnotationKey: .lineEndingStyles) as? [String] == ["/None", "/ClosedArrow"], "lines")
    check(PDFAnnotation.lineStyle(fromName: "/Circle") == .circle && PDFAnnotation.lineStyle(fromName: "Circle") == PDFLineStyle.none, "lines")

    // Text.
    let text = make(.freeText)
    text.alignment = .center
    text.font = NSFont(name: "Helvetica", size: 20)
    text.fontColor = NSColor(srgbRed: 0, green: 0.5, blue: 1, alpha: 1)
    check(text.value(forAnnotationKey: .defaultAppearance) as? String == "/Helvetica 20 Tf 0.000 0.500 1.000 rg" && text.font!.fontName == "Helvetica", "text")
    check(text.value(forAnnotationKey: .quadding) as? Int == 1, "text")
    let note = make(.text)
    check(note.iconType == .note, "icons")
    note.iconType = .help
    check(note.value(forAnnotationKey: .iconName) as? String == "/Help", "icons")

    // Links go to one place.
    let link = make(.link), page = PDFPage()
    link.url = URL(string: "https://example.com")
    check(link.action is PDFActionURL, "links")
    link.destination = PDFDestination(page: page, at: .zero)
    check(link.url == nil && link.action is PDFActionGoTo && link.value(forAnnotationKey: .action) is PDFActionGoTo && link.annotationKeyValues["/A"] == nil, "links")

    // Fields.
    let field = make(.widget)
    field.widgetFieldType = .text
    check(field.fieldName!.hasPrefix("text") && field.isActivatableTextField && field.widgetControlType == .checkBoxControl, "text fields")
    field.isReadOnly = true
    field.isMultiline = true
    field.hasComb = true
    check(field.value(forAnnotationKey: .widgetFieldFlags) as? Int == 1 | 4096 | 1 << 24 && !field.isActivatableTextField, "text fields")
    let button = make(.widget)
    button.widgetFieldType = .button
    check(button.widgetControlType == .checkBoxControl && button.buttonWidgetState == .offState && button.buttonWidgetStateString == "Yes", "buttons")
    button.widgetControlType = .radioButtonControl
    button.buttonWidgetStateString = "A"
    button.buttonWidgetState = .onState
    check(button.value(forAnnotationKey: .widgetValue) as? String == "A" && button.value(forAnnotationKey: .widgetFieldFlags) as? Int == 32768, "buttons")
    button.allowsToggleToOff = false
    check(button.value(forAnnotationKey: .widgetFieldFlags) as? Int == 32768 | 16384, "buttons")
    let choice = make(.widget)
    choice.widgetFieldType = .choice
    choice.choices = ["One", "Two"]
    check(choice.isListChoice && choice.values! == [] && choice.choices! == ["One", "Two"] && make(.widget).choices! == [], "choices")
    choice.values = ["1", "2"]
    check((choice.value(forAnnotationKey: .widgetOptions) as! [[String]]) == [["1", "One"], ["2", "Two"]] && choice.choices! == ["One", "Two"], "choices")
    choice.isListChoice = false
    check(choice.value(forAnnotationKey: .widgetFieldFlags) as? Int == 131072, "choices")

    // On a page.
    page.addAnnotation(highlight)
    page.addAnnotation(highlight)
    page.addAnnotation(note)
    check(page.annotations.count == 3 && note.popup!.bounds == CGRect(x: 35, y: 46, width: 72, height: 36), "notes")
    check(highlight.page === page && page.annotation(at: CGPoint(x: 5, y: 5)) === note, "pages")
    note.shouldDisplay = false
    check(page.annotation(at: CGPoint(x: 5, y: 5)) == nil, "pages")
    page.removeAnnotation(note)
    check(note.page == nil && page.annotations.count == 1, "pages")

    // Drawing.
    let ink = PDFAnnotation(bounds: CGRect(x: 10, y: 10, width: 20, height: 20), forType: .ink, withProperties: nil)
    let path = NSBezierPath()
    path.move(to: CGPoint(x: 0, y: 10))
    path.line(to: CGPoint(x: 20, y: 10))
    ink.add(path)
    ink.border!.lineWidth = 4
    ink.color = .red
    page.addAnnotation(ink)
    var canvas = Canvas(60, 60)
    page.draw(with: .mediaBox, to: canvas.context)
    check(canvas.isRed(20, 20) && canvas.isEmpty(20, 25) && canvas.isEmpty(5, 20), "drawing")
    page.displaysAnnotations = false
    canvas = Canvas(60, 60)
    page.draw(with: .mediaBox, to: canvas.context)
    check(canvas.isEmpty(20, 20), "drawing")

    let archive = try! NSKeyedArchiver.archivedData(withRootObject: ink, requiringSecureCoding: false)
    let reader = try! NSKeyedUnarchiver(forReadingFrom: archive)
    reader.requiresSecureCoding = false
    let restored = reader.decodeObject(forKey: NSKeyedArchiveRootObjectKey) as! PDFAnnotation
    check(restored.type == "Ink" && restored.bounds == ink.bounds && restored.paths!.count == 1 && restored.border!.lineWidth == 4, "archives")
    let copy = ink.copy() as! PDFAnnotation
    copy.border!.lineWidth = 1
    check(ink.border!.lineWidth == 4 && copy.page == nil, "copies")
}

func testValues() {
    let document = PDFDocument(data: sample)!, first = document.page(at: 0)!, second = document.page(at: 1)!
    let border = PDFBorder()
    check(border.style == .solid && border.lineWidth == 1 && border.dashPattern == nil && border.borderKeyValues.count == 2, "borders")
    let looks = PDFAppearanceCharacteristics()
    check(looks.controlType == .unknownControl && looks.rotation == 0 && looks.appearanceCharacteristicsKeyValues.count == 1, "characteristics")

    let place = PDFDestination(page: first, at: CGPoint(x: 1, y: 2))
    check(place.zoom == kPDFDestinationUnspecifiedValue && place.description == "XYZ, page = 0, left = 1.0, top = 2.0, zoom = N/A", "destinations")
    check(place.compare(PDFDestination(page: second, at: .zero)) == .orderedAscending, "destinations")
    check(place.compare(PDFDestination(page: first, at: CGPoint(x: 0, y: 9))) == .orderedDescending && place.compare(place) == .orderedSame, "destinations")

    check(PDFActionNamed(name: .firstPage).description == "Named Action - Go to first page" && PDFActionNamed(name: .print).type == "Named", "actions")
    check(PDFActionResetForm().fieldsIncludedAreCleared && PDFActionResetForm().fields == nil && PDFActionResetForm().type == "ResetForm", "actions")
    check(PDFActionRemoteGoTo(pageIndex: 2, at: .zero, fileURL: URL(fileURLWithPath: "/a.pdf")).type == "GoToR", "actions")

    let root = PDFOutline(), child = PDFOutline(), other = PDFOutline()
    root.insertChild(child, at: 0)
    root.insertChild(other, at: 0)
    check(child.index == 1 && child.parent === root && root.label == "" && !root.isOpen, "outlines")
    child.destination = place
    check(child.action is PDFActionGoTo, "outlines")
    child.action = PDFActionNamed(name: .find)
    check(child.destination == nil, "outlines")
    child.removeFromParent()
    check(root.numberOfChildren == 1 && child.parent == nil, "outlines")

    let selection = PDFSelection(document: document)
    check(selection.pages.isEmpty && selection.string == nil && selection.bounds(for: first).isNull && selection.numberOfTextRanges(on: first) == 0, "selections")
    check(selection.range(at: 0, on: first).location == NSNotFound && selection.selectionsByLine().isEmpty, "selections")
}
