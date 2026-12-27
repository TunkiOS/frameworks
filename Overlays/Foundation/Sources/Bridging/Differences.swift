// CollectionDifference and its changes bridge to NSOrderedCollectionDifference
// and NSOrderedCollectionChange, a missing association being NSNotFound.
//
// Nothing here copies between the two index spaces: both count a removal in
// the old collection and an insertion in the new one.

@available(macOS 10.15, iOS 13, tvOS 13, watchOS 6, *)
extension CollectionDifference.Change: _ObjectiveCBridgeable {
    public typealias _ObjectiveCType = NSOrderedCollectionChange

    @_semantics("convertToObjectiveC")
    public func _bridgeToObjectiveC() -> NSOrderedCollectionChange {
        let kind: NSCollectionChangeType, place: Int, item: ChangeElement, partner: Int?
        switch self {
        case let .insert(offset, element, associated): (kind, place, item, partner) = (.insert, offset, element, associated)
        case let .remove(offset, element, associated): (kind, place, item, partner) = (.remove, offset, element, associated)
        }
        return NSOrderedCollectionChange(object: item, type: kind, index: place, associatedIndex: partner ?? NSNotFound)
    }

    public static func _forceBridgeFromObjectiveC(_ source: NSOrderedCollectionChange, result: inout CollectionDifference.Change?) {
        guard _conditionallyBridgeFromObjectiveC(source, result: &result) else {
            preconditionFailure("The change's object is not a \(ChangeElement.self)")
        }
    }

    /// False, leaving nil, for an object that is not an element.
    @discardableResult
    public static func _conditionallyBridgeFromObjectiveC(_ source: NSOrderedCollectionChange, result: inout CollectionDifference.Change?) -> Bool {
        result = nil
        guard let item = source.object as? ChangeElement else { return false }
        let partner = source.associatedIndex == NSNotFound ? nil : source.associatedIndex
        result = source.changeType == .insert
            ? .insert(offset: source.index, element: item, associatedWith: partner)
            : .remove(offset: source.index, element: item, associatedWith: partner)
        return true
    }

    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSOrderedCollectionChange?) -> CollectionDifference.Change {
        var result: CollectionDifference.Change?
        _forceBridgeFromObjectiveC(source!, result: &result)
        return result!
    }
}

@available(macOS 10.15, iOS 13, tvOS 13, watchOS 6, *)
extension CollectionDifference: _ObjectiveCBridgeable {
    public typealias _ObjectiveCType = NSOrderedCollectionDifference

    @_semantics("convertToObjectiveC")
    public func _bridgeToObjectiveC() -> NSOrderedCollectionDifference {
        NSOrderedCollectionDifference(changes: map { $0._bridgeToObjectiveC() })
    }

    public static func _forceBridgeFromObjectiveC(_ source: NSOrderedCollectionDifference, result: inout CollectionDifference?) {
        guard _conditionallyBridgeFromObjectiveC(source, result: &result) else {
            preconditionFailure("The difference is not one of \(ChangeElement.self) elements")
        }
    }

    /// False, leaving nil, when an object is not an element or the changes do not fit together.
    @discardableResult
    public static func _conditionallyBridgeFromObjectiveC(_ source: NSOrderedCollectionDifference, result: inout CollectionDifference?) -> Bool {
        result = nil
        var changes: [Change] = []
        for list in [source.removals, source.insertions] {
            for each in list {
                var change: Change?
                guard Change._conditionallyBridgeFromObjectiveC(each, result: &change) else { return false }
                changes.append(change!)
            }
        }
        result = CollectionDifference(changes)
        return result != nil
    }

    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSOrderedCollectionDifference?) -> CollectionDifference {
        var result: CollectionDifference?
        _forceBridgeFromObjectiveC(source!, result: &result)
        return result!
    }
}
