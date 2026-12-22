import Foundation
import UIKitPrivate

// Pasteboards over UIKitPrivate's store, kept in the process: a pasteboard
// object is a handle on a named board, and the convenience properties turn
// strings, URLs, images and colors into items of the types UIKit uses.

/// The board a pasteboard object stands for.
final class PasteboardHandle: @unchecked Sendable {
    var board: PasteboardBoard?
}

@objc @implementation
extension UIPasteboard {
    @nonobjc final let handle = PasteboardHandle()

    @objc(generalPasteboard) class var general: UIPasteboard { GeneralPasteboard.shared }

    @objc(pasteboardWithName:create:)
    class func pasteboard(name: UIPasteboard.Name, create: Bool) -> UIPasteboard? {
        UIPasteboard.made(for: PasteboardStore.shared.board(named: name.rawValue))
    }

    @objc(pasteboardWithUniqueName) class func withUniqueName() -> UIPasteboard {
        UIPasteboard.made(for: PasteboardStore.shared.uniqueBoard())
    }

    @objc var name: UIPasteboard.Name { UIPasteboard.Name(rawValue: board.name) }

    @objc(removePasteboardWithName:) class func remove(withName name: UIPasteboard.Name) {
        PasteboardStore.shared.remove(named: name.rawValue)
        NotificationCenter.default.post(name: NSNotification.Name("UIPasteboardRemovedNotification"), object: nil)
    }

    @objc(persistent) var isPersistent: Bool {
        @objc(isPersistent) get { true }
    }

    @objc var changeCount: Int { board.changeCount }

    @objc(pasteboardTypes) var types: [String] { board.types }

    @objc(containsPasteboardTypes:) func contains(pasteboardTypes: [String]) -> Bool {
        !board.indexes(withAnyOf: pasteboardTypes).isEmpty
    }

    @objc(dataForPasteboardType:) func data(forPasteboardType pasteboardType: String) -> Data? {
        board.firstValue(for: pasteboardType).flatMap { PasteboardValues.data(of: $0, as: pasteboardType) }
    }

    @objc(valueForPasteboardType:) func value(forPasteboardType pasteboardType: String) -> Any? {
        board.firstValue(for: pasteboardType).flatMap { PasteboardValues.value(of: $0, as: pasteboardType) }
    }

    @objc(setValue:forPasteboardType:) func setValue(_ value: Any, forPasteboardType pasteboardType: String) {
        write(PasteboardValues.isPropertyList(value) ? [[pasteboardType: value]] : [])
    }

    @objc(setData:forPasteboardType:) func setData(_ data: Data, forPasteboardType pasteboardType: String) {
        write([[pasteboardType: data]])
    }

    @objc var numberOfItems: Int { board.items.count }

    @objc(pasteboardTypesForItemSet:) func types(forItemSet itemSet: IndexSet?) -> [[String]]? {
        board.types(at: itemSet.map(Array.init))
    }

    @objc(containsPasteboardTypes:inItemSet:) func contains(pasteboardTypes: [String], inItemSet itemSet: IndexSet?) -> Bool {
        let matching = Set(board.indexes(withAnyOf: pasteboardTypes))
        let chosen = itemSet.map(Array.init) ?? Array(board.items.indices)
        return chosen.contains(where: matching.contains)
    }

    @objc(itemSetWithPasteboardTypes:) func itemSet(withPasteboardTypes pasteboardTypes: [String]) -> IndexSet? {
        IndexSet(board.indexes(withAnyOf: pasteboardTypes))
    }

    @objc(valuesForPasteboardType:inItemSet:) func values(forPasteboardType pasteboardType: String, inItemSet itemSet: IndexSet?) -> [Any]? {
        board.values(for: pasteboardType, at: itemSet.map(Array.init)).compactMap { PasteboardValues.value(of: $0, as: pasteboardType) }
    }

    @objc(dataForPasteboardType:inItemSet:) func data(forPasteboardType pasteboardType: String, inItemSet itemSet: IndexSet?) -> [Data]? {
        board.values(for: pasteboardType, at: itemSet.map(Array.init)).compactMap { PasteboardValues.data(of: $0, as: pasteboardType) }
    }

    @objc var items: [[String: Any]] {
        get { board.items }
        set { write(newValue) }
    }

    @objc(addItems:) func addItems(_ items: [[String: Any]]) {
        notify(board.append(items))
    }

    @objc(setItems:options:) func setItems(_ items: [[String: Any]], options: [UIPasteboard.OptionsKey: Any]) {
        write(items)
    }

    @objc var string: String? {
        get { strings?.first ?? url?.absoluteString }
        set { write(newValue.map { [[PasteboardTypes.strings[0]: $0]] } ?? []) }
    }

    @objc var strings: [String]? {
        get { board.values(for: PasteboardTypes.strings[0], at: nil).compactMap(PasteboardValues.string(of:)) }
        set { write((newValue ?? []).map { [PasteboardTypes.strings[0]: $0] }) }
    }

    @objc(URL) var url: URL? {
        get { urls?.first }
        set { write(newValue.map { [[PasteboardTypes.urls[0]: $0 as NSURL]] } ?? []) }
    }

    @objc(URLs) var urls: [URL]? {
        get { board.values(for: PasteboardTypes.urls[0], at: nil).compactMap(PasteboardValues.url(of:)) }
        set { write((newValue ?? []).map { [PasteboardTypes.urls[0]: $0 as NSURL] }) }
    }

    @objc var image: UIImage? {
        get { images?.first }
        set { write(newValue.map { [[PasteboardTypes.images[0]: $0]] } ?? []) }
    }

    @objc var images: [UIImage]? {
        get {
            board.items.compactMap { item in
                PasteboardTypes.images.lazy.compactMap { item[$0] }.compactMap(PasteboardValues.image(of:)).first
            }
        }
        set { write((newValue ?? []).map { [PasteboardTypes.images[0]: $0] }) }
    }

    @objc var color: UIColor? {
        get { colors?.first }
        set { write(newValue.map { [[PasteboardTypes.colors[0]: $0]] } ?? []) }
    }

    @objc var colors: [UIColor]? {
        get { board.values(for: PasteboardTypes.colors[0], at: nil).compactMap { $0 as? UIColor } }
        set { write((newValue ?? []).map { [PasteboardTypes.colors[0]: $0] }) }
    }

    @objc var hasStrings: Bool { !(strings ?? []).isEmpty }
    @objc var hasURLs: Bool { !(urls ?? []).isEmpty }
    @objc var hasImages: Bool { !(images ?? []).isEmpty }
    @objc var hasColors: Bool { !(colors ?? []).isEmpty }
}

extension UIPasteboard {
    /// The Swift initializer for the class method `+pasteboardWithName:create:`.
    public convenience init?(name: UIPasteboard.Name, create: Bool) {
        self.init()
        handle.board = PasteboardStore.shared.board(named: name.rawValue)
    }

    /// A pasteboard object for a board.
    @nonobjc static func made(for board: PasteboardBoard) -> UIPasteboard {
        let pasteboard = UIPasteboard()
        pasteboard.handle.board = board
        return pasteboard
    }

    /// The board: a new unnamed one for an object made with `init`.
    @nonobjc var board: PasteboardBoard {
        if let board = handle.board { return board }
        let board = PasteboardStore.shared.uniqueBoard()
        handle.board = board
        return board
    }

    /// Replaces the items and posts the change.
    @nonobjc func write(_ items: [[String: Any]]) {
        notify(board.replace(with: items))
    }

    @nonobjc func notify(_ change: (added: [String], removed: [String])) {
        NotificationCenter.default.post(name: NSNotification.Name("UIPasteboardChangedNotification"), object: self,
                                        userInfo: ["UIPasteboardChangedTypesAddedKey": change.added,
                                                   "UIPasteboardChangedTypesRemovedKey": change.removed])
    }
}

/// The general pasteboard, one object for the process.
private enum GeneralPasteboard {
    static let shared = UIPasteboard.made(for: PasteboardStore.shared.board(named: "com.apple.UIKit.pboard.general"))
}

/// Turning values on a pasteboard into the kinds UIKit hands out.
enum PasteboardValues {
    /// Data for a value: its own, or text, a URL's text, or an image encoded
    /// as the type asks.
    static func data(of value: Any, as type: String) -> Data? {
        switch value {
        case let data as Data: return data
        case let string as String: return Data(string.utf8)
        case let url as URL: return Data(url.absoluteString.utf8)
        case let image as UIImage: return type == "public.jpeg" ? image.jpegData(compressionQuality: 1) : image.pngData()
        default: return nil
        }
    }

    /// A value as it is handed out for a type.
    ///
    /// QUIRK: values of types UIKit does not know come back as data, even
    /// when a string was written; observed by writing strings under made-up
    /// types on Mac Catalyst 27.0, pinned by the pasteboard checks in
    /// Tests/PasteboardTests.swift.
    static func value(of value: Any, as type: String) -> Any? {
        if PasteboardTypes.strings.contains(type) { return string(of: value) }
        if PasteboardTypes.urls.contains(type) { return url(of: value) }
        if PasteboardTypes.images.contains(type) { return image(of: value) }
        if PasteboardTypes.colors.contains(type) { return value as? UIColor }
        return data(of: value, as: type) ?? value
    }

    static func string(of value: Any) -> String? {
        if let string = value as? String { return string }
        if let data = value as? Data { return String(data: data, encoding: .utf8) }
        return nil
    }

    static func url(of value: Any) -> URL? {
        if let url = value as? URL { return url }
        return string(of: value).flatMap(URL.init(string:))
    }

    static func image(of value: Any) -> UIImage? {
        if let image = value as? UIImage { return image }
        if let data = value as? Data { return UIImage(data: data) }
        return nil
    }

    /// Whether a value can be written as it is: a property list type or a URL.
    static func isPropertyList(_ value: Any) -> Bool {
        switch value {
        case is String, is Data, is NSNumber, is Date, is URL, is NSArray, is NSDictionary: return true
        default: return false
        }
    }
}
