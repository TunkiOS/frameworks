import Foundation

@objc @implementation
extension UIAccessibilityCustomRotorSearchPredicate {
    @nonobjc final let predicateRecord = RotorPredicateRecord()

    /// The item the search starts from, for the category that declares it.
    @objc(currentItem) final var startItem: UIAccessibilityCustomRotorItemResult? {
        get { predicateRecord.currentItem }
        set { predicateRecord.currentItem = newValue }
    }

    /// The way the search goes.
    @objc var searchDirection: UIAccessibilityCustomRotor.Direction {
        get { predicateRecord.direction }
        set { predicateRecord.direction = newValue }
    }
}

/// A predicate's values. QUIRK: a new predicate has no current item and
/// searches back, although the SDK calls the item non-null; observed on
/// Mac Catalyst 27.0, pinned by runAccessibilityTests.
final class RotorPredicateRecord {
    var currentItem: UIAccessibilityCustomRotorItemResult?
    var direction = UIAccessibilityCustomRotor.Direction.previous
}

@objc @implementation
extension UIAccessibilityCustomRotor {
    @nonobjc final let rotorRecord = RotorRecord()

    /// QUIRK: a rotor made with nothing has no name and no block, though the
    /// properties are declared non-null, and takes them when they are set;
    /// observed on Mac Catalyst 27.0, pinned by runNewValueTests.
    @objc override init() { super.init() }

    /// Makes a rotor with a name.
    @objc(initWithName:itemSearchBlock:) convenience init(name: String,
                                                          itemSearch itemSearchBlock: @escaping UIAccessibilityCustomRotor.Search) {
        self.init(attributedName: NSAttributedString(string: name), itemSearch: itemSearchBlock)
    }

    /// Makes a rotor with an attributed name.
    @objc(initWithAttributedName:itemSearchBlock:) init(attributedName: NSAttributedString,
                                                        itemSearch itemSearchBlock: @escaping UIAccessibilityCustomRotor.Search) {
        super.init()
        rotorRecord.attributedName = attributedName.copy() as! NSAttributedString
        rotorRecord.search = itemSearchBlock
    }

    /// Makes a rotor of a system kind, with an empty name.
    @objc(initWithSystemType:itemSearchBlock:) convenience init(systemType type: UIAccessibilityCustomRotor.SystemRotorType,
                                                                itemSearch itemSearchBlock: @escaping UIAccessibilityCustomRotor.Search) {
        self.init(attributedName: NSAttributedString(), itemSearch: itemSearchBlock)
        rotorRecord.systemType = type
    }

    /// The plain name.
    @objc var name: String! {
        get { rotorRecord.attributedName?.string }
        set { rotorRecord.attributedName = NSAttributedString(string: newValue ?? "") }
    }

    /// The name with its attributes.
    @objc var attributedName: NSAttributedString! {
        get { rotorRecord.attributedName }
        set { rotorRecord.attributedName = newValue?.copy() as? NSAttributedString }
    }

    /// The block that finds items.
    @objc var itemSearchBlock: UIAccessibilityCustomRotor.Search! {
        get { rotorRecord.search }
        set { rotorRecord.search = newValue }
    }

    /// The system kind.
    @objc var systemRotorType: UIAccessibilityCustomRotor.SystemRotorType { rotorRecord.systemType }
}

/// A rotor's values.
final class RotorRecord {
    var attributedName: NSAttributedString?
    var search: UIAccessibilityCustomRotor.Search?
    var systemType = UIAccessibilityCustomRotor.SystemRotorType.none
}

@objc @implementation
extension UIAccessibilityCustomRotorItemResult {
    @nonobjc final let resultRecord = RotorResultRecord()

    /// Makes a result with no element and no range, to be given them.
    @objc override init() { super.init() }

    /// Makes a result for an element and a range of its text.
    @objc(initWithTargetElement:targetRange:) init(targetElement: any NSObjectProtocol, targetRange: UITextRange?) {
        self.targetElement = targetElement
        super.init()
        resultRecord.range = targetRange
    }

    /// The element, not retained.
    @objc weak var targetElement: (any NSObjectProtocol)?

    /// The range of text.
    @objc var targetRange: UITextRange? {
        get { resultRecord.range }
        set { resultRecord.range = newValue }
    }
}

/// A result's values.
final class RotorResultRecord {
    var range: UITextRange?
}
