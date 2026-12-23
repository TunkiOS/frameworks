#if os(macOS)
import Foundation

// Search fields. The cell keeps the search settings and gives the
// rectangles of the magnifying glass, the text and the clear button; the
// field passes its settings on to its cell.

/// The search field classes whose cell class was set, which then answer as their superclass does.
nonisolated(unsafe) private var searchCellClassSet = Set<ObjectIdentifier>()

/// The width of each button and its distance from the edge.
private let buttonWidth: CGFloat = 16
private let buttonInset: CGFloat = 4

@objc @implementation
extension NSSearchField {
    /// A search field cell, until another class is set.
    @objc public override class var cellClass: AnyClass? {
        get { searchCellClassSet.contains(ObjectIdentifier(self)) ? super.cellClass : NSSearchFieldCell.self }
        set {
            searchCellClassSet.insert(ObjectIdentifier(self))
            super.cellClass = newValue
        }
    }

    @nonobjc private final var searchCell: NSSearchFieldCell? { cell as? NSSearchFieldCell }

    /// The cell's text rectangle for the bounds.
    @objc var searchTextBounds: NSRect { searchCell?.searchTextRect(forBounds: bounds) ?? bounds }
    /// The cell's magnifying glass rectangle for the bounds.
    @objc var searchButtonBounds: NSRect {
        searchCell?.searchButtonRect(forBounds: bounds) ?? NSRect(x: buttonInset, y: 0, width: buttonWidth, height: bounds.height)
    }
    /// The cell's clear button rectangle for the bounds.
    @objc var cancelButtonBounds: NSRect {
        searchCell?.cancelButtonRect(forBounds: bounds) ?? NSRect(x: bounds.width - buttonInset - buttonWidth, y: 0, width: buttonWidth, height: bounds.height)
    }
    /// The cell's recent searches.
    @objc var recentSearches: [String] {
        get { searchCell?.recentSearches ?? [] }
        set { searchCell?.recentSearches = newValue }
    }
    /// The cell's autosave name.
    @objc var recentsAutosaveName: NSSearchField.RecentsAutosaveName? {
        get { searchCell?.recentsAutosaveName }
        set { searchCell?.recentsAutosaveName = newValue }
    }
    /// The cell's menu template.
    @objc var searchMenuTemplate: NSMenu? {
        get { searchCell?.searchMenuTemplate }
        set { searchCell?.searchMenuTemplate = newValue }
    }
    /// The cell's setting.
    @objc var sendsWholeSearchString: Bool {
        get { searchCell?.sendsWholeSearchString ?? false }
        set { searchCell?.sendsWholeSearchString = newValue }
    }
    /// The cell's setting.
    @objc var maximumRecents: Int {
        get { searchCell?.maximumRecents ?? 0 }
        set { searchCell?.maximumRecents = newValue }
    }
    /// The cell's setting.
    @objc var sendsSearchStringImmediately: Bool {
        get { searchCell?.sendsSearchStringImmediately ?? false }
        set { searchCell?.sendsSearchStringImmediately = newValue }
    }
}

@objc @implementation
extension NSSearchFieldCell {
    private var searchButton: NSButtonCell?
    private var cancelButton: NSButtonCell?
    private var menuTemplate: NSMenu?
    private var wholeString = false
    private var recentsLimit = -1
    private var recents: [String] = []
    private var autosaveName: String?
    private var immediately = false

    /// A rounded cell, as a text field cell begins.
    @objc override init() {
        super.init()
        bezelStyle = .roundedBezel
    }

    /// A rounded cell holding the string; a search field makes its cell bezeled.
    @objc(initTextCell:) override init(textCell string: String) {
        super.init(textCell: string)
        bezelStyle = .roundedBezel
    }

    /// A bezeled, rounded cell from an archive, with its NSSendsWholeSearchString setting.
    @objc(initWithCoder:) public required init(coder: NSCoder) {
        super.init(coder: coder)
        wholeString = coder.decodeBool(forKey: "NSSendsWholeSearchString")
        // 255 stands for no limit.
        if let limit = coder.archivedInteger("NSMaximumRecents"), limit != 255 { recentsLimit = limit }
        searchButton = coder.decodeObject(forKey: "NSSearchButtonCell") as? NSButtonCell
        cancelButton = coder.decodeObject(forKey: "NSCancelButtonCell") as? NSButtonCell
        autosaveName = coder.decodeObject(forKey: "NSRecentsAutosaveName") as? String
        menuTemplate = coder.decodeObject(forKey: "NSSearchMenuTemplate") as? NSMenu
        var length = 0
        if let flags = coder.decodeBytes(forKey: "NSSearchFieldFlags", returnedLength: &length), length > 0 { immediately = flags[0] & 8 != 0 }
        isBezeled = true
        bezelStyle = .roundedBezel
    }

    /// Writes the buttons, the limit and name of the recent searches and when the action is sent.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        coder.encodePresent(searchButton, forKey: "NSSearchButtonCell")
        coder.encodePresent(cancelButton, forKey: "NSCancelButtonCell")
        coder.encodePresent(menuTemplate, forKey: "NSSearchMenuTemplate")
        coder.encodePresent(autosaveName, forKey: "NSRecentsAutosaveName")
        coder.encode(recentsLimit < 0 ? 255 : recentsLimit, forKey: "NSMaximumRecents")
        if wholeString { coder.encode(true, forKey: "NSSendsWholeSearchString") }
        coder.encodeBytes([immediately ? 0x0e : 0x06, 0, 0, 0], length: 4, forKey: "NSSearchFieldFlags")
    }

    /// The magnifying glass's cell, made the first time it is asked for.
    @objc var searchButtonCell: NSButtonCell? {
        get {
            if searchButton == nil { searchButton = NSButtonCell() }
            return searchButton
        }
        set { searchButton = newValue }
    }
    /// The clear button's cell, made the first time it is asked for.
    @objc var cancelButtonCell: NSButtonCell? {
        get {
            if cancelButton == nil { cancelButton = NSButtonCell() }
            return cancelButton
        }
        set { cancelButton = newValue }
    }

    /// Between the buttons, three points in from the top and bottom.
    @objc(searchTextRectForBounds:) func searchTextRect(forBounds rect: NSRect) -> NSRect {
        let side = buttonInset + buttonWidth + 2
        return NSRect(x: rect.minX + side, y: rect.minY + 3, width: max(0, rect.width - 2 * side), height: max(0, rect.height - 6))
    }
    /// At the left, the full height.
    @objc(searchButtonRectForBounds:) func searchButtonRect(forBounds rect: NSRect) -> NSRect {
        NSRect(x: rect.minX + buttonInset, y: rect.minY, width: buttonWidth, height: rect.height)
    }
    /// At the right, the full height.
    @objc(cancelButtonRectForBounds:) func cancelButtonRect(forBounds rect: NSRect) -> NSRect {
        NSRect(x: rect.maxX - buttonInset - buttonWidth, y: rect.minY, width: buttonWidth, height: rect.height)
    }

    /// The menu template.
    @objc var searchMenuTemplate: NSMenu? {
        get { menuTemplate }
        set { menuTemplate = newValue }
    }
    /// Whether only Return sends the action.
    @objc var sendsWholeSearchString: Bool {
        get { wholeString }
        set { wholeString = newValue }
    }
    /// How many recent searches are kept, or -1 for no limit; the list is cut to it.
    /// QUIRK: -1 until set; observed on macOS 27.0.1, pinned by TextKitTests.
    @objc var maximumRecents: Int {
        get { recentsLimit }
        set {
            recentsLimit = newValue
            if recentsLimit >= 0, recents.count > recentsLimit { recents.removeLast(recents.count - recentsLimit) }
        }
    }
    /// The recent searches, at most the maximum.
    @objc var recentSearches: [String]! {
        get { recents }
        set { recents = recentsLimit >= 0 ? Array((newValue ?? []).prefix(recentsLimit)) : (newValue ?? []) }
    }
    /// The autosave name.
    @objc var recentsAutosaveName: NSSearchField.RecentsAutosaveName? {
        get { autosaveName }
        set { autosaveName = newValue }
    }
    /// Whether each change sends the action at once.
    @objc var sendsSearchStringImmediately: Bool {
        get { immediately }
        set { immediately = newValue }
    }
}
#endif
