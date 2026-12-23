import UIKitPrivate
import Foundation

@objc @implementation
extension UILocalizedIndexedCollation {
    @nonobjc final let collation = IndexedCollation.english

    /// The titles of the sections: A to Z and "#".
    @objc var sectionTitles: [String] { collation.sectionTitles }

    /// The titles of the section index: the same as the sections'.
    @objc var sectionIndexTitles: [String] { collation.sectionIndexTitles }

    /// The section at the same position.
    @objc(sectionForSectionIndexTitleAtIndex:) func section(forSectionIndexTitle indexTitleIndex: Int) -> Int {
        collation.section(forSectionIndexTitleAt: indexTitleIndex)
    }

    /// The section of the first letter of the string the selector gives, written in Latin letters
    /// without diacritics; "#" for anything else.
    @objc(sectionForObject:collationStringSelector:) func section(for object: Any, collationStringSelector selector: Selector) -> Int {
        collation.section(forFoldedString: Self.folded(Self.string(of: object, selector)))
    }

    /// The objects in the order of their strings, compared as the user's language does; objects with
    /// equal strings keep their order.
    @objc(sortedArrayFromArray:collationStringSelector:) func sortedArray(from array: [Any], collationStringSelector selector: Selector) -> [Any] {
        IndexedCollation.stableSorted(array, key: { Self.string(of: $0, selector) }) { $0.localizedCompare($1) == .orderedAscending }
    }
}

extension UILocalizedIndexedCollation {
    @nonobjc static func string(of object: Any, _ selector: Selector) -> String {
        let target = object as AnyObject
        guard target.responds(to: selector) else { return "" }
        return target.perform(selector)?.takeUnretainedValue() as? String ?? ""
    }

    @nonobjc static func folded(_ string: String) -> String {
        let latin = string.applyingTransform(.toLatin, reverse: false) ?? string
        return latin.folding(options: [.diacriticInsensitive, .caseInsensitive, .widthInsensitive], locale: Locale(identifier: "en")).uppercased()
    }
}
