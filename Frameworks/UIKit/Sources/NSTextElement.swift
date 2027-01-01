import Foundation

// The elements of TextKit 2: a piece of a document placed by its range,
// paragraphs of attributed text, and the items of a text list. A list
// item's text is its marker between tabs, then its contents and a line
// break. Black-box facts below were checked on Mac Catalyst 27.0 and are
// pinned by TextKitTests.

@objc @implementation
extension NSTextElement {
    /// The element's parent; set by a list element for its children.
    @nonobjc final weak var parentStore: NSTextElement?

    /// An element with no content manager, placed nowhere.
    @objc override init() { super.init() }

    /// An element of the content manager, placed nowhere yet.
    @objc(initWithTextContentManager:) init(textContentManager: NSTextContentManager?) {
        self.textContentManager = textContentManager
        super.init()
    }

    /// The content manager, not retained.
    @objc weak var textContentManager: NSTextContentManager?

    /// Where the element is in the document.
    @objc var elementRange: NSTextRange?

    /// None for an element that holds no others.
    @objc var childElements: [NSTextElement] { [] }

    /// The element holding this one; behind parentElement.
    @objc(_compatParentElement) private var parentReference: NSTextElement? { parentStore }

    /// Whether the element stands for content of the document: yes, but for an item of a list with nothing of its own.
    ///
    /// QUIRK: an item with neither contents nor marker attributes answers no. Empty contents, or an empty dictionary of
    /// attributes, are enough for a yes; observed on Mac Catalyst 27.0, pinned by runObjectDefaultTests.
    @objc var isRepresentedElement: Bool {
        guard let item = self as? NSTextListElement else { return true }
        return item.contents != nil || item.markerAttributes != nil
    }
}

@objc @implementation
extension NSTextParagraph {
    private var text = NSAttributedString()

    /// A paragraph with no text.
    ///
    /// QUIRK: the system's answers nil for its text, though that is declared as never nil; the text here is empty.
    /// Observed on Mac Catalyst 27.0, pinned by runObjectDefaultTests.
    @objc override init() { super.init() }

    /// A paragraph of the text; an empty one for nil.
    @objc(initWithAttributedString:) init(attributedString: NSAttributedString?) {
        text = attributedString ?? NSAttributedString()
        super.init(textContentManager: nil)
    }

    /// The text.
    @objc var attributedString: NSAttributedString { text }

    /// The length of the line break the text ends in.
    @nonobjc private final var separatorLength: Int {
        let string = text.string as NSString
        guard string.length > 0 else { return 0 }
        var start = 0, end = 0, contentsEnd = 0
        string.getParagraphStart(&start, end: &end, contentsEnd: &contentsEnd, for: NSRange(location: string.length - 1, length: 0))
        return end - contentsEnd
    }

    /// The text before the line break, placed in the document; nil while the paragraph is placed nowhere.
    @objc var paragraphContentRange: NSTextRange? {
        guard let range = elementRange else { return nil }
        let start = textOffset(of: range.location)
        return textRange(NSRange(location: start, length: text.length - separatorLength))
    }

    /// The line break the text ends in, placed in the document; nil while the paragraph is placed nowhere.
    @objc var paragraphSeparatorRange: NSTextRange? {
        guard let range = elementRange else { return nil }
        let start = textOffset(of: range.location)
        return textRange(NSRange(location: start + text.length - separatorLength, length: separatorLength))
    }
}

@objc @implementation
extension NSTextListElement {
    private var list: NSTextList
    private var body: NSAttributedString?
    private var marker: [NSAttributedString.Key: Any]?
    private var children: [NSTextListElement]
    private weak var listParent: NSTextListElement?

    /// An item with no contents, of a list with no marker.
    ///
    /// QUIRK: the system's answers nil for the list, though that is declared as never nil; observed on Mac Catalyst 27.0, pinned by runObjectDefaultTests.
    @objc override init() {
        list = NSTextList(markerFormat: NSTextList.MarkerFormat(""), options: 0)
        children = []
        super.init()
    }

    /// An item of the list, with the contents and the children given; the children take it as their parent.
    @objc(initWithParentElement:textList:contents:markerAttributes:childElements:)
    init(parent: NSTextListElement?, textList: NSTextList, contents: NSAttributedString?, markerAttributes: [NSAttributedString.Key: Any]?, children: [NSTextListElement]?) {
        list = textList
        body = contents
        marker = markerAttributes
        self.children = children ?? []
        super.init(attributedString: nil)
        parentStore = parent
        listParent = parent
        for child in self.children {
            child.parentStore = self
            child.listParent = self
        }
    }

    @objc var textList: NSTextList { list }
    @objc var contents: NSAttributedString? { body }
    @objc var markerAttributes: [NSAttributedString.Key: Any]? { marker }
    @objc public override var childElements: [NSTextListElement] { children }

    /// QUIRK: the marker's number is the item's place among its parent's children counting from 1, and 0 for an item with no parent, whatever the list's starting number; the line break is added even when the contents end in one. An item with marker attributes and no contents has its marker and a line break, all with those attributes. One with neither gives an empty string, where the system's answers nil, though that is declared as never nil. Observed on Mac Catalyst 27.0, pinned by TextKitTests and runObjectDefaultTests.
    @objc public override var attributedString: NSAttributedString {
        guard body != nil || marker != nil else { return NSAttributedString() }
        let number = (listParent?.children.firstIndex { $0 === self }).map { $0 + 1 } ?? 0
        let style = NSParagraphStyle.default
        var markerAttributes = marker ?? [:]
        markerAttributes[.paragraphStyle] = style
        let result = NSMutableAttributedString(string: "\t\(list.marker(forItemNumber: number))\t\(body == nil ? "\n" : "")", attributes: markerAttributes)
        guard let body else { return result }
        let contents = NSMutableAttributedString(attributedString: body)
        contents.append(NSAttributedString(string: "\n"))
        contents.addAttribute(.paragraphStyle, value: style, range: NSRange(location: 0, length: contents.length))
        result.append(contents)
        return result
    }
}
