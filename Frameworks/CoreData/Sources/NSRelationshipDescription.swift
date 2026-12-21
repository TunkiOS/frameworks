import Foundation
import CoreDataPrivate

@objc @implementation
extension NSRelationshipDescription {
    @nonobjc final private unowned(unsafe) var storedDestination: NSEntityDescription?
    @nonobjc final private unowned(unsafe) var storedInverse: NSRelationshipDescription?
    @nonobjc final private var storedMaxCount: UInt = 0
    @nonobjc final private var storedMinCount: UInt = 0
    @nonobjc final private var storedDeleteRule: NSDeleteRule = .nullifyDeleteRule
    @nonobjc final private var storedOrdered = false

    /// The entity of the objects at the other end; not retained.
    @objc(destinationEntity)
    unowned(unsafe) var destinationEntity: NSEntityDescription? {
        get { storedDestination }
        set { storedDestination = newValue }
    }

    /// The relationship that leads back from the destination; not retained.
    @objc(inverseRelationship)
    unowned(unsafe) var inverseRelationship: NSRelationshipDescription? {
        get { storedInverse }
        set { storedInverse = newValue }
    }

    /// The most objects the relationship may hold; 0 for no limit.
    @objc(maxCount)
    var maxCount: UInt {
        get { storedMaxCount }
        set { storedMaxCount = newValue }
    }

    /// The fewest objects the relationship must hold.
    @objc(minCount)
    var minCount: UInt {
        get { storedMinCount }
        set { storedMinCount = newValue }
    }

    /// What happens to the destination objects when the source object is deleted; nullify for a
    /// new relationship.
    @objc(deleteRule)
    var deleteRule: NSDeleteRule {
        get { storedDeleteRule }
        set { storedDeleteRule = newValue }
    }

    // QUIRK: a relationship is to-many unless its maximum count is exactly 1, so a new one (maximum
    // 0, no limit) is to-many. Observed on macOS 27 by reading isToMany of a new
    // NSRelationshipDescription; pinned by the "descriptions" block of Tests/main.swift.
    /// Whether the relationship may hold more than one object.
    @objc(toMany)
    var isToMany: Bool { @objc(isToMany) get { storedMaxCount != 1 } }

    /// Whether the relationship keeps its objects in order.
    @objc(ordered)
    var isOrdered: Bool {
        @objc(isOrdered) get { storedOrdered }
        set { storedOrdered = newValue }
    }
}

extension NSRelationshipDescription {
    /// Archives the relationship's destination and inverse (as objects and by name), counts,
    /// delete rule and order.
    @nonobjc final func encodeRelationshipSettings(with coder: NSCoder) {
        coder.encodeObject(storedDestination, forKey: .destinationEntity)
        coder.encodeObject(storedDestination?.name, forKey: .destinationEntityName)
        coder.encodeObject(storedInverse, forKey: .inverseRelationship)
        coder.encodeObject(storedInverse?.name, forKey: .inverseRelationshipName)
        coder.encodeInteger(Int(storedMinCount), forKey: .minCount)
        coder.encodeInteger(Int(storedMaxCount), forKey: .maxCount)
        coder.encodeInteger(Int(storedDeleteRule.rawValue), forKey: .deleteRule)
        coder.encodeFlag(storedOrdered, forKey: .isOrdered)
    }

    /// Reads the settings `encodeRelationshipSettings(with:)` archives. The destination and inverse
    /// stay unretained: the model that holds them keeps them alive.
    @nonobjc final func decodeRelationshipSettings(from coder: NSCoder) {
        storedDestination = coder.decodeDescriptions(.destinationEntity, as: NSEntityDescription.self)
        storedInverse = coder.decodeDescriptions(.inverseRelationship, as: NSRelationshipDescription.self)
        storedMinCount = UInt(clamping: coder.decodeInteger(.minCount))
        storedMaxCount = UInt(clamping: coder.decodeInteger(.maxCount))
        storedDeleteRule = NSDeleteRule(rawValue: ArchiveLayout.deleteRule(code: Int64(coder.decodeInteger(.deleteRule))).rawValue) ?? .nullifyDeleteRule
        storedOrdered = coder.decodeFlag(.isOrdered)
    }

    /// Gives another relationship this one's settings.
    @nonobjc final func copyRelationshipSettings(to target: NSRelationshipDescription) {
        target.storedDestination = storedDestination
        target.storedInverse = storedInverse
        target.storedMaxCount = storedMaxCount
        target.storedMinCount = storedMinCount
        target.storedDeleteRule = storedDeleteRule
        target.storedOrdered = storedOrdered
    }
}
