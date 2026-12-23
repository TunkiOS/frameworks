import Foundation
import UIKitPrivate

// Item providers, objects and pattern detection on the in-process
// pasteboards. Providers are read when they are set, so what is pasted is
// what they gave at that moment.

@objc(ItemProviders) @implementation
extension UIPasteboard {
    /// Persistence is set by the system; the call is ignored.
    @objc(setPersistent:) func setPersistent(_ persistent: Bool) {}

    /// One provider per item, offering each type's data.
    @objc var itemProviders: [NSItemProvider] {
        get { board.items.map(PasteboardProviders.provider(for:)) }
        set { setItemProviders(newValue, localOnly: false, expirationDate: nil) }
    }

    /// Replaces the items with what the providers give, until the date.
    @objc(setItemProviders:localOnly:expirationDate:)
    func setItemProviders(_ itemProviders: [NSItemProvider], localOnly: Bool, expirationDate: Date?) {
        write(itemProviders.map(PasteboardProviders.item(from:)))
        expire(at: expirationDate)
    }

    /// The same: no clipboard history is kept here to hide the items from.
    @objc(setItemProviders:localOnly:expirationDate:concealed:)
    func setItemProviders(_ itemProviders: [NSItemProvider], localOnly: Bool, expirationDate: Date?, concealed: Bool) {
        setItemProviders(itemProviders, localOnly: localOnly, expirationDate: expirationDate)
    }

    /// Replaces the items with the objects, one item each.
    @objc(setObjects:) func setObjects(_ objects: [any NSItemProviderWriting]) {
        setObjects(objects, localOnly: false, expirationDate: nil)
    }

    /// Replaces the items with the objects, until the date.
    @objc(setObjects:localOnly:expirationDate:)
    func setObjects(_ objects: [any NSItemProviderWriting], localOnly: Bool, expirationDate: Date?) {
        setItemProviders(objects.map { NSItemProvider(object: $0) }, localOnly: localOnly, expirationDate: expirationDate)
    }

    /// The same: no clipboard history is kept here to hide the items from.
    @objc(setObjects:localOnly:expirationDate:concealed:)
    func setObjects(_ objects: [any NSItemProviderWriting], localOnly: Bool, expirationDate: Date?, concealed: Bool) {
        setObjects(objects, localOnly: localOnly, expirationDate: expirationDate)
    }

    /// Which patterns the first item's text matches.
    @objc(detectPatternsForPatterns:completionHandler:)
    func __detectPatterns(forPatterns patterns: Set<UIPasteboard.DetectionPattern>,
                          completionHandler: @escaping (Set<UIPasteboard.DetectionPattern>?, (any Error)?) -> Void) {
        let found = PasteboardDetection.patterns(patterns, in: detectionTexts(nil).first ?? nil)
        DispatchQueue.main.async { completionHandler(found, nil) }
    }

    /// Which patterns each chosen item's text matches.
    @objc(detectPatternsForPatterns:inItemSet:completionHandler:)
    func __detectPatterns(forPatterns patterns: Set<UIPasteboard.DetectionPattern>, inItemSet itemSet: IndexSet?,
                          completionHandler: @escaping ([Set<UIPasteboard.DetectionPattern>]?, (any Error)?) -> Void) {
        let found = detectionTexts(itemSet).map { PasteboardDetection.patterns(patterns, in: $0) }
        DispatchQueue.main.async { completionHandler(found, nil) }
    }

    /// The values the first item's text gives.
    @objc(detectValuesForPatterns:completionHandler:)
    func __detectValues(forPatterns patterns: Set<UIPasteboard.DetectionPattern>,
                        completionHandler: @escaping ([UIPasteboard.DetectionPattern: Any]?, (any Error)?) -> Void) {
        let found = PasteboardDetection.values(patterns, in: detectionTexts(nil).first ?? nil)
        DispatchQueue.main.async { completionHandler(found, nil) }
    }

    /// The values each chosen item's text gives.
    @objc(detectValuesForPatterns:inItemSet:completionHandler:)
    func __detectValues(forPatterns patterns: Set<UIPasteboard.DetectionPattern>, inItemSet itemSet: IndexSet?,
                        completionHandler: @escaping ([[UIPasteboard.DetectionPattern: Any]]?, (any Error)?) -> Void) {
        let found = detectionTexts(itemSet).map { PasteboardDetection.values(patterns, in: $0) }
        DispatchQueue.main.async { completionHandler(found, nil) }
    }
}

extension UIPasteboard {
    /// The text of each chosen item, or of every item; nil for an item with
    /// none. Indexes past the end are left out.
    @nonobjc func detectionTexts(_ itemSet: IndexSet?) -> [String?] {
        let items = board.items
        let chosen = itemSet.map { $0.filter { $0 < items.count } } ?? Array(items.indices)
        return chosen.map { index in
            let item = items[index]
            for type in PasteboardTypes.strings + PasteboardTypes.urls {
                if let value = item[type], let text = PasteboardValues.string(of: value) ?? PasteboardValues.url(of: value)?.absoluteString {
                    return text
                }
            }
            return nil
        }
    }

    /// Empties the pasteboard at the date, unless it has been written since.
    @nonobjc func expire(at date: Date?) {
        guard let date else { return }
        let count = changeCount
        DispatchQueue.main.asyncAfter(deadline: .now() + max(0, date.timeIntervalSinceNow)) { [self] in
            if changeCount == count { write([]) }
        }
    }
}

/// Moving items between pasteboard dictionaries and item providers.
enum PasteboardProviders {
    /// A provider offering the data of each of the item's types.
    static func provider(for item: [String: Any]) -> NSItemProvider {
        let provider = NSItemProvider()
        for (type, value) in item.sorted(by: { $0.key < $1.key }) {
            let data = PasteboardValues.data(of: value, as: type)
            provider.registerDataRepresentation(forTypeIdentifier: type, visibility: .all) { completion in
                completion(data, nil)
                return nil
            }
        }
        return provider
    }

    /// The item a provider gives: the data of each type it registers, read
    /// now. A type whose data does not come within a few seconds is left out.
    static func item(from provider: NSItemProvider) -> [String: Any] {
        var item: [String: Any] = [:]
        let lock = NSLock()
        for type in provider.registeredTypeIdentifiers {
            let done = DispatchSemaphore(value: 0)
            _ = provider.loadDataRepresentation(forTypeIdentifier: type) { data, _ in
                if let data {
                    lock.lock()
                    item[type] = PasteboardTypes.strings.contains(type) ? (String(data: data, encoding: .utf8) as Any? ?? data) : data
                    lock.unlock()
                }
                done.signal()
            }
            _ = done.wait(timeout: .now() + 5)
        }
        lock.lock()
        defer { lock.unlock() }
        return item
    }
}

/// Finding detection patterns in pasteboard text.
enum PasteboardDetection {
    /// The data detector's kinds for the patterns that look inside the text.
    static let matchPatterns: [(UIPasteboard.DetectionPattern, NSTextCheckingResult.CheckingType)] = [
        (UIPasteboard.DetectionPattern(rawValue: "com.apple.uikit.pasteboard-detection-pattern.dd.link"), .link),
        (UIPasteboard.DetectionPattern(rawValue: "com.apple.uikit.pasteboard-detection-pattern.dd.phone"), .phoneNumber),
        (UIPasteboard.DetectionPattern(rawValue: "com.apple.uikit.pasteboard-detection-pattern.dd.email"), .link),
        (UIPasteboard.DetectionPattern(rawValue: "com.apple.uikit.pasteboard-detection-pattern.dd.address"), .address),
        (UIPasteboard.DetectionPattern(rawValue: "com.apple.uikit.pasteboard-detection-pattern.dd.event"), .date),
        (UIPasteboard.DetectionPattern(rawValue: "com.apple.uikit.pasteboard-detection-pattern.dd.flight"), .transitInformation),
    ]

    /// The patterns the text matches. Shipment tracking numbers and money
    /// amounts have no detector here and are never found.
    static func patterns(_ patterns: Set<UIPasteboard.DetectionPattern>, in text: String?) -> Set<UIPasteboard.DetectionPattern> {
        guard let text else { return [] }
        var found = Set<UIPasteboard.DetectionPattern>()
        let whole = Set(patterns.compactMap { PasteboardTextPattern(rawValue: $0.rawValue) })
        for match in PasteboardPatterns.matches(whole, in: text) { found.insert(UIPasteboard.DetectionPattern(rawValue: match.rawValue)) }
        for (pattern, kind) in matchPatterns where patterns.contains(pattern) {
            if detects(kind, in: text, email: pattern.rawValue.hasSuffix(".email")) { found.insert(pattern) }
        }
        return found
    }

    /// The values for the patterns the text matches: the text itself for a
    /// web address or search, the number for a number. The patterns that look
    /// inside the text give no values, as their match objects cannot be made
    /// here.
    static func values(_ patterns: Set<UIPasteboard.DetectionPattern>, in text: String?) -> [UIPasteboard.DetectionPattern: Any] {
        guard let text else { return [:] }
        var values: [UIPasteboard.DetectionPattern: Any] = [:]
        let whole = Set(patterns.compactMap { PasteboardTextPattern(rawValue: $0.rawValue) })
        for match in PasteboardPatterns.matches(whole, in: text) {
            let key = UIPasteboard.DetectionPattern(rawValue: match.rawValue)
            switch match {
            case .probableWebURL, .probableWebSearch: values[key] = text
            case .number: values[key] = PasteboardPatterns.number(in: text).map { NSNumber(value: $0) }
            }
        }
        return values
    }

    /// Whether the data detector finds the kind in the text; for links,
    /// whether it finds a mail address or another link.
    static func detects(_ kind: NSTextCheckingResult.CheckingType, in text: String, email: Bool) -> Bool {
        guard let detector = try? NSDataDetector(types: kind.rawValue) else { return false }
        let matches = detector.matches(in: text, range: NSRange(text.startIndex..., in: text))
        guard kind == .link else { return !matches.isEmpty }
        return matches.contains { ($0.url?.scheme?.lowercased() == "mailto") == email }
    }
}
