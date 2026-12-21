import Foundation
import CoreDataPrivate

@objc @implementation
extension NSPersistentHistoryToken {
    @nonobjc final var storedNumbers: [String: Int64] = [:]

    /// Tokens are encoded securely.
    @objc(supportsSecureCoding)
    class var supportsSecureCoding: Bool { true }

    /// Tokens do not change, so a copy is the token itself.
    @objc(copyWithZone:)
    func copy(with zone: NSZone? = nil) -> Any {
        self
    }

    /// Archives the last transaction number of each store.
    @objc(encodeWithCoder:)
    func encode(with coder: NSCoder) {
        coder.encodeObject(storedNumbers.mapValues { NSNumber(value: $0) } as NSDictionary, forKey: .historyTokenNumbers)
    }

    /// A token of no stores.
    public override init() {
        super.init()
    }

    /// Reads a token archived by -encodeWithCoder:.
    @objc(initWithCoder:)
    public required init?(coder: NSCoder) {
        super.init()
        for (key, value) in coder.decodePropertyList(.historyTokenNumbers) as? [String: NSNumber] ?? [:] {
            storedNumbers[key] = value.int64Value
        }
    }

    // QUIRK: a token describes itself by the dictionary of its stores' last transaction numbers,
    // and tokens of equal numbers are equal. Observed on macOS 27 by printing and comparing tokens
    // and their copies; pinned by Tests/History.swift.
    /// The token and its stores' last transaction numbers.
    public override var description: String {
        "<NSPersistentHistoryToken - \((storedNumbers.mapValues { NSNumber(value: $0) } as NSDictionary).description)>"
    }

    /// Equal to a token of the same stores and numbers.
    public override func isEqual(_ object: Any?) -> Bool {
        (object as? NSPersistentHistoryToken)?.storedNumbers == storedNumbers
    }

    /// A hash of the stores and numbers.
    public override var hash: Int {
        storedNumbers.reduce(0) { $0 ^ $1.key.hashValue ^ $1.value.hashValue }
    }
}

extension NSPersistentHistoryToken {
    /// A token marking the last transaction of each store.
    @nonobjc static func make(_ numbers: [String: Int64]) -> NSPersistentHistoryToken {
        let token = (self as AnyObject).perform(NSSelectorFromString("new"))!.takeRetainedValue() as! NSPersistentHistoryToken
        token.storedNumbers = numbers
        return token
    }
}
