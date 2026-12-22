#if os(macOS)
import Foundation

// A controller of a dictionary. Its content is the dictionary; it arranges
// one key-value pair for each entry, plus the included keys the dictionary
// lacks and less the excluded ones, then filters and sorts the pairs as an
// array controller does. A pair keeps a weak link to its controller, and
// changing its key or value changes the dictionary.

@objc @implementation
extension NSDictionaryControllerKeyValuePair {
    private var pairKey: String?
    private var pairValue: Any?
    private var pairLocalizedKey: String?
    private var pairIncluded = false
    private weak var pairController: NSDictionaryController?

    /// The key; setting it moves the entry to the new key.
    @objc var key: String? {
        get { pairKey }
        set {
            let old = pairKey
            pairKey = newValue
            pairController?.moveEntry(from: old, to: newValue, value: pairValue)
        }
    }
    /// The value; setting it stores it under the key.
    @objc var value: Any? {
        get { pairValue }
        set {
            pairValue = newValue
            if let pairKey { pairController?.store(newValue, forKey: pairKey) }
        }
    }
    /// The name shown for the key.
    @objc var localizedKey: String? {
        get { pairLocalizedKey }
        set { pairLocalizedKey = newValue }
    }
    /// Whether the key is an included key.
    @objc(explicitlyIncluded) var isExplicitlyIncluded: Bool { @objc(isExplicitlyIncluded) get { pairIncluded } }
}

extension NSDictionaryControllerKeyValuePair {
    /// A pair linked to the controller, with its key, value, shown name and inclusion.
    @nonobjc static func make(controller: NSDictionaryController?, key: String?, value: Any?, localizedKey: String?, included: Bool) -> NSDictionaryControllerKeyValuePair {
        let pair = (NSDictionaryControllerKeyValuePair.self as NSObject.Type).init() as! NSDictionaryControllerKeyValuePair
        pair.pairController = controller
        pair.refresh(key: key, value: value, localizedKey: localizedKey, included: included)
        return pair
    }
    /// Sets the pair's fields without touching the dictionary.
    @nonobjc func refresh(key: String?, value: Any?, localizedKey: String?, included: Bool) {
        pairKey = key
        pairValue = value
        pairLocalizedKey = localizedKey
        pairIncluded = included
    }
    /// The pair's key and value, as read without side effects.
    @nonobjc var entry: (key: String?, value: Any?) { (pairKey, pairValue) }
}

@objc @implementation
extension NSDictionaryController {
    private var dictionaryInitialKey = "key"
    private var dictionaryInitialValue: Any = "value"
    private var dictionaryIncluded: [String] = []
    private var dictionaryExcluded: [String] = []
    private var dictionaryLocalized: [String: String] = [:]
    private var dictionaryTable: String?
    private var dictionaryPairs: [String: NSDictionaryControllerKeyValuePair] = [:]

    /// A new pair with no key or value, linked to the controller.
    /// QUIRK: the pair has neither the initial key nor the initial value; those are given when it is added. Observed on macOS 27.0.1 through NSDictionaryController.newObject(), pinned by ListControlTests.
    @objc public override func newObject() -> Any {
        NSDictionaryControllerKeyValuePair.make(controller: self, key: nil, value: nil, localizedKey: nil, included: false)
    }

    /// The key of new entries.
    @objc var initialKey: String {
        get { dictionaryInitialKey }
        set { dictionaryInitialKey = newValue }
    }
    /// The value of new entries.
    @objc var initialValue: Any {
        get { dictionaryInitialValue }
        set { dictionaryInitialValue = newValue }
    }
    /// Keys always shown.
    @objc var includedKeys: [String] {
        get { dictionaryIncluded }
        set { dictionaryIncluded = newValue; rearrangeObjects() }
    }
    /// Keys never shown.
    @objc var excludedKeys: [String] {
        get { dictionaryExcluded }
        set { dictionaryExcluded = newValue; rearrangeObjects() }
    }
    /// Names shown for keys.
    @objc var localizedKeyDictionary: [String: String] {
        get { dictionaryLocalized }
        set { dictionaryLocalized = newValue; rearrangeObjects() }
    }
    /// The strings table for names of keys.
    @objc var localizedKeyTable: String? {
        get { dictionaryTable }
        set { dictionaryTable = newValue; rearrangeObjects() }
    }

    /// The dictionary's pairs, the included keys it lacks added and the excluded keys left out, in key order, then filtered and sorted.
    @objc(arrangeObjects:) public override func arrange(_ objects: [Any]) -> [Any] {
        let dictionary = entries
        var keys = dictionary.keys.filter { !dictionaryExcluded.contains($0) }.sorted()
        for key in dictionaryIncluded where !keys.contains(key) && !dictionaryExcluded.contains(key) { keys.append(key) }
        var pairs: [String: NSDictionaryControllerKeyValuePair] = [:]
        let arranged = keys.map { key -> NSDictionaryControllerKeyValuePair in
            let pair = dictionaryPairs[key] ?? .make(controller: self, key: nil, value: nil, localizedKey: nil, included: false)
            pair.refresh(key: key, value: dictionary[key], localizedKey: shownName(of: key), included: dictionaryIncluded.contains(key))
            pairs[key] = pair
            return pair
        }
        dictionaryPairs = pairs
        return super.arrange(arranged)
    }

    /// Adds a pair's entry: its key, or the initial key made unique, with its value, or the initial value.
    @objc(addObject:) public override func addObject(_ object: Any) { addEntry(of: object) }
    /// Adds the pair's entry; the arrangement decides where it shows.
    @objc(insertObject:atArrangedObjectIndex:) public override func insert(_ object: Any, atArrangedObjectIndex index: UInt) { addEntry(of: object) }

    /// Removes the entries of the pairs at the arranged indexes.
    @objc(removeObjectsAtArrangedObjectIndexes:) public override func remove(atArrangedObjectIndexes indexes: IndexSet) {
        let pairs = (arrangedObjects as? [NSDictionaryControllerKeyValuePair]) ?? []
        removeEntries(indexes.filter { $0 < pairs.count }.map { pairs[$0] })
    }
    /// Removes the entry of the pair at the arranged index.
    @objc(removeObjectAtArrangedObjectIndex:) public override func remove(atArrangedObjectIndex index: UInt) {
        remove(atArrangedObjectIndexes: IndexSet(integer: Int(index)))
    }
    /// Removes the entries of the pairs.
    @objc(removeObjects:) public override func remove(contentsOf objects: [Any]) {
        removeEntries(objects.compactMap { $0 as? NSDictionaryControllerKeyValuePair })
    }
    /// Removes the entry of the pair.
    @objc(removeObject:) public override func removeObject(_ object: Any) { remove(contentsOf: [object]) }
    /// Removes the selected pairs' entries.
    @objc(remove:) public override func remove(_ sender: Any?) { remove(atArrangedObjectIndexes: selectionIndexes) }
}

extension NSDictionaryController {
    /// Adds a pair's entry: its key, or the initial key made unique, with its value, or the initial value.
    @nonobjc func addEntry(of object: Any) {
        guard let pair = object as? NSDictionaryControllerKeyValuePair else { return }
        let key = pair.entry.key ?? uniqueKey(initialKey)
        let value = pair.entry.value ?? initialValue
        pair.refresh(key: key, value: value, localizedKey: shownName(of: key), included: includedKeys.contains(key))
        keepPair(pair, forKey: key)
        store(value, forKey: key)
    }

    /// Keeps the pair as the one arranged for the key.
    @nonobjc func keepPair(_ pair: NSDictionaryControllerKeyValuePair, forKey key: String) {
        dictionaryPairs[key] = pair
    }

    /// The content's entries with string keys.
    @nonobjc var entries: [String: Any] {
        var result: [String: Any] = [:]
        (content as? NSDictionary)?.forEach { key, value in if let key = key as? String { result[key] = value } }
        return result
    }

    /// The content as a dictionary that can be changed, made one if it is not.
    @nonobjc var mutableEntries: NSMutableDictionary {
        if let dictionary = content as? NSMutableDictionary { return dictionary }
        let dictionary = NSMutableDictionary(dictionary: (content as? NSDictionary) ?? [:])
        willChangeValue(forKey: "content")
        setValue(dictionary, forKeyPath: "content")
        didChangeValue(forKey: "content")
        return dictionary
    }

    /// The name shown for a key: the localized key dictionary's, else the strings table's, else the key.
    @nonobjc func shownName(of key: String) -> String {
        if let name = localizedKeyDictionary[key] { return name }
        if let table = localizedKeyTable { return Bundle.main.localizedString(forKey: key, value: key, table: table) }
        return key
    }

    /// The key, or the key followed by the first number from 1 that makes it unused.
    @nonobjc func uniqueKey(_ key: String) -> String {
        let used = entries
        guard used[key] != nil else { return key }
        var number = 1
        while used["\(key)\(number)"] != nil { number += 1 }
        return "\(key)\(number)"
    }

    /// Stores the value under the key and arranges again.
    @nonobjc func store(_ value: Any?, forKey key: String) {
        let dictionary = mutableEntries
        willChangeValue(forKey: "content")
        dictionary[key] = value
        didChangeValue(forKey: "content")
        rearrangeObjects()
    }

    /// Moves an entry to a new key, or takes it out for a nil key.
    @nonobjc func moveEntry(from old: String?, to new: String?, value: Any?) {
        let dictionary = mutableEntries
        willChangeValue(forKey: "content")
        if let old { dictionary.removeObject(forKey: old) }
        if let new { dictionary[new] = value }
        didChangeValue(forKey: "content")
        rearrangeObjects()
    }

    /// Takes the pairs' entries out and arranges again.
    @nonobjc func removeEntries(_ pairs: [NSDictionaryControllerKeyValuePair]) {
        guard !pairs.isEmpty else { return }
        let dictionary = mutableEntries
        willChangeValue(forKey: "content")
        for pair in pairs { if let key = pair.entry.key { dictionary.removeObject(forKey: key) } }
        didChangeValue(forKey: "content")
        rearrangeObjects()
    }
}
#endif
