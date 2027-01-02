import Foundation
import UIKitPrivate
import UniformTypeIdentifiers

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
        !board.indexes(withAnyOf: pasteboardTypes, matches: PasteboardValues.matches).isEmpty
    }

    @objc(dataForPasteboardType:) func data(forPasteboardType pasteboardType: String) -> Data? {
        board.items.first.flatMap { PasteboardValues.data(in: $0, as: pasteboardType) }
    }

    @objc(valueForPasteboardType:) func value(forPasteboardType pasteboardType: String) -> Any? {
        board.items.first.flatMap { PasteboardValues.value(in: $0, as: pasteboardType) }
    }

    @objc(setValue:forPasteboardType:) func setValue(_ value: Any, forPasteboardType pasteboardType: String) {
        write([[pasteboardType: value]])
    }

    @objc(setData:forPasteboardType:) func setData(_ data: Data, forPasteboardType pasteboardType: String) {
        write([[pasteboardType: data]])
    }

    @objc var numberOfItems: Int { board.items.count }

    @objc(pasteboardTypesForItemSet:) func types(forItemSet itemSet: IndexSet?) -> [[String]]? {
        board.items(at: itemSet.map(Array.init)).map(\.types)
    }

    @objc(containsPasteboardTypes:inItemSet:) func contains(pasteboardTypes: [String], inItemSet itemSet: IndexSet?) -> Bool {
        let matching = Set(board.indexes(withAnyOf: pasteboardTypes, matches: PasteboardValues.matches))
        let chosen = itemSet.map(Array.init) ?? Array(board.items.indices)
        return chosen.contains(where: matching.contains)
    }

    @objc(itemSetWithPasteboardTypes:) func itemSet(withPasteboardTypes pasteboardTypes: [String]) -> IndexSet? {
        IndexSet(board.indexes(withAnyOf: pasteboardTypes, matches: PasteboardValues.matches))
    }

    @objc(valuesForPasteboardType:inItemSet:) func values(forPasteboardType pasteboardType: String, inItemSet itemSet: IndexSet?) -> [Any]? {
        board.items(at: itemSet.map(Array.init)).compactMap { PasteboardValues.value(in: $0, as: pasteboardType) }
    }

    @objc(dataForPasteboardType:inItemSet:) func data(forPasteboardType pasteboardType: String, inItemSet itemSet: IndexSet?) -> [Data]? {
        board.items(at: itemSet.map(Array.init)).compactMap { PasteboardValues.data(in: $0, as: pasteboardType) }
    }

    @objc var items: [[String: Any]] {
        get { board.items.map { item in Dictionary(uniqueKeysWithValues: item.types.map { ($0, PasteboardValues.shown(item.values[$0]!, as: $0)) }) } }
        set { write(newValue) }
    }

    @objc(addItems:) func addItems(_ items: [[String: Any]]) {
        notify(board.append(items.compactMap(PasteboardValues.item)))
    }

    @objc(setItems:options:) func setItems(_ items: [[String: Any]], options: [UIPasteboard.OptionsKey: Any]) {
        write(items)
        expire(at: options[.expirationDate] as? Date)
    }

    // The properties for one value are about the first item; those for several, and the questions, about every item.

    /// The first item's text, or the text of its URL.
    @objc var string: String? {
        get { board.items.first.flatMap(PasteboardValues.string(in:)) }
        set { strings = newValue.map { [$0] } }
    }

    @objc var strings: [String]? {
        get { board.items.compactMap(PasteboardValues.string(in:)) }
        set { write(items: (newValue ?? []).map(PasteboardValues.item(text:))) }
    }

    @objc(URL) var url: URL? {
        get { board.items.first.flatMap(PasteboardValues.url(in:)) }
        set { urls = newValue.map { [$0] } }
    }

    @objc(URLs) var urls: [URL]? {
        get { board.items.compactMap(PasteboardValues.url(in:)) }
        set { write(items: (newValue ?? []).map(PasteboardValues.item(url:))) }
    }

    @objc var image: UIImage? {
        get { board.items.first.flatMap(PasteboardValues.image(in:)) }
        set { images = newValue.map { [$0] } }
    }

    @objc var images: [UIImage]? {
        get { board.items.compactMap(PasteboardValues.image(in:)) }
        set { write(items: (newValue ?? []).map(PasteboardValues.item(image:))) }
    }

    @objc var color: UIColor? {
        get { board.items.first.flatMap(PasteboardValues.color(in:)) }
        set { colors = newValue.map { [$0] } }
    }

    @objc var colors: [UIColor]? {
        get { board.items.compactMap(PasteboardValues.color(in:)) }
        set { write((newValue ?? []).map { [PasteboardTypes.colors[0]: $0] }) }
    }

    // These look at the types alone, not at the data.
    @objc var hasStrings: Bool { has(PasteboardValues.plainText) || hasURLs }
    @objc var hasURLs: Bool { has(PasteboardTypes.urls[0]) }
    @objc var hasImages: Bool { has(PasteboardTypes.images[0]) || has("public.image") }
    @objc var hasColors: Bool { has(PasteboardTypes.colors[0]) }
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
        write(items: items.compactMap(PasteboardValues.item))
    }

    @nonobjc func write(items: [PasteboardItem]) {
        notify(board.replace(with: items))
    }

    /// Whether any item has the type or a kind of it.
    @nonobjc func has(_ type: String) -> Bool { contains(pasteboardTypes: [type]) }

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
    static let plainText = "public.plain-text"

    /// Whether a type is another or a kind of it.
    static func matches(_ type: String, _ other: String) -> Bool {
        guard type != other else { return true }
        guard let type = UTType(type), let other = UTType(other) else { return false }
        return type.conforms(to: other)
    }

    // MARK: Items

    /// The item a dictionary makes: without the values that cannot be written, and none when nothing is left.
    static func item(_ values: [String: Any]) -> PasteboardItem? {
        var kept = values.filter { isWritable($0.value) }
        // An image under an encoding's type is that encoding, and reads back with a pixel for a point.
        for (type, value) in kept where value is UIImage && type != PasteboardTypes.images[0] { kept[type] = data(of: value, as: type) }
        return kept.isEmpty ? nil : PasteboardItem(kept)
    }

    /// The item of a string.
    ///
    /// QUIRK: one that is an address, scheme and all, is written as a URL too; observed for 26 strings on Mac Catalyst 27.0, pinned by
    /// runPasteboardKindTests. The system's item for a file's address has no `public.url`, though it has URLs; here it has.
    static func item(text: String) -> PasteboardItem {
        var values: [String: Any] = [PasteboardTypes.strings[0]: text]
        if let url = URL(string: text), url.scheme != nil { values.merge(item(url: url).values) { old, _ in old } }
        return PasteboardItem(values)
    }

    /// The item of a URL; a file's has a type more.
    static func item(url: URL) -> PasteboardItem {
        var values: [String: Any] = [PasteboardTypes.urls[0]: url as NSURL]
        if url.isFileURL { values[PasteboardTypes.fileURL] = url as NSURL }
        return PasteboardItem(values)
    }

    /// The item of an image, which is encoded when its data is asked for.
    static func item(image: UIImage) -> PasteboardItem {
        PasteboardItem(Dictionary(uniqueKeysWithValues: PasteboardTypes.images.map { ($0, image) }))
    }

    /// The text of an item, or of its URL.
    static func string(in item: PasteboardItem) -> String? {
        item.type(for: PasteboardTypes.strings[0], matches: { type, _ in matches(type, plainText) }).flatMap { string(of: item.values[$0]!) }
            ?? url(in: item)?.absoluteString
    }

    static func url(in item: PasteboardItem) -> URL? { item.values[PasteboardTypes.urls[0]].flatMap(url(of:)) }

    static func image(in item: PasteboardItem) -> UIImage? {
        item.type(for: PasteboardTypes.images[0], matches: { type, _ in matches(type, "public.image") }).flatMap { image(of: item.values[$0]!, as: $0) }
    }

    static func color(in item: PasteboardItem) -> UIColor? { item.values[PasteboardTypes.colors[0]].flatMap(color(of:)) }

    /// An item's value for a type, or for the first type it has that is a kind of that one; text also from a URL.
    static func value(in item: PasteboardItem, as type: String) -> Any? {
        if let found = item.type(for: type, matches: matches) { return value(of: item.values[found]!, as: type, kept: found) }
        return PasteboardTypes.strings.contains(type) ? string(in: item) : nil
    }

    static func data(in item: PasteboardItem, as type: String) -> Data? {
        item.type(for: type, matches: matches).flatMap { data(of: item.values[$0]!, as: $0) }
    }

    /// A value as the list of items has it.
    static func shown(_ value: Any, as type: String) -> Any { self.value(of: value, as: type, kept: type) ?? value }

    // MARK: Values

    /// Data for a value: its own, or text, a URL's text, an image encoded as the type asks, a color's archive, or a property list.
    static func data(of value: Any, as type: String) -> Data? {
        switch value {
        case let data as Data: return data
        case let string as String: return Data(string.utf8)
        case let url as URL: return Data(url.absoluteString.utf8)
        case let image as UIImage:
            switch type {
            case PasteboardTypes.images[0]: return try? NSKeyedArchiver.archivedData(withRootObject: image, requiringSecureCoding: true)
            case "public.jpeg": return image.jpegData(compressionQuality: 1)
            case "public.heic": return ImageFiles.encode(image, type: .heic, quality: nil)
            default: return image.pngData()
            }
        case let color as UIColor: return try? NSKeyedArchiver.archivedData(withRootObject: color, requiringSecureCoding: true)
        default: return try? PropertyListSerialization.data(fromPropertyList: value, format: .binary, options: 0)
        }
    }

    /// A value as it is handed out for a type, which is kept under that type or another.
    ///
    /// QUIRK: values of types UIKit does not know come back as data, even
    /// when a string or a list was written; observed by writing them under made-up
    /// types on Mac Catalyst 27.0, pinned by the pasteboard checks in
    /// Tests/PasteboardTests.swift.
    static func value(of value: Any, as type: String, kept: String) -> Any? {
        if PasteboardTypes.strings.contains(type) { return string(of: value) }
        if PasteboardTypes.urls.contains(type) || type == PasteboardTypes.fileURL { return url(of: value) }
        if PasteboardTypes.images.contains(type) || type == "com.compuserve.gif" { return image(of: value, as: kept) ?? value }
        if PasteboardTypes.colors.contains(type) { return color(of: value) }
        return data(of: value, as: kept)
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

    static func image(of value: Any, as type: String) -> UIImage? {
        if let image = value as? UIImage { return image }
        return (value as? Data).flatMap { try? UIImage.object(withItemProviderData: $0, typeIdentifier: type) }
    }

    static func color(of value: Any) -> UIColor? {
        if let color = value as? UIColor { return color }
        return (value as? Data).flatMap { try? UIColor.object(withItemProviderData: $0, typeIdentifier: PasteboardTypes.colors[0]) }
    }

    /// Whether a value can be written: a property list, a URL, an image or a color.
    static func isWritable(_ value: Any) -> Bool {
        value is URL || value is UIImage || value is UIColor || PropertyListSerialization.propertyList(value, isValidFor: .binary)
    }
}
