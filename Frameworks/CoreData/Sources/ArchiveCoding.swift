import Foundation
import CoreDataPrivate

// The coder calls the descriptions' NSCoding methods share. Values are written with the coder's
// keyed methods under the keys `ArchiveKey` lists, and read with the classes each key may hold, so
// that secure coders accept them; the unarchiver makes each object of the class that was archived,
// which may be a program's subclass of the class asked for.

extension NSCoder {
    /// The classes of values a property list holds, which user info and default values are made of.
    @nonobjc static let propertyListClasses: [AnyClass] = [
        NSString.self, NSNumber.self, NSDate.self, NSData.self, NSArray.self, NSDictionary.self, NSSet.self,
        NSUUID.self, NSURL.self, NSNull.self,
    ]

    /// Writes an object, or null, under a key.
    @nonobjc final func encodeObject(_ object: Any?, forKey key: ArchiveKey) {
        encode(object, forKey: key.rawValue)
    }

    /// Writes an integer under a key.
    @nonobjc final func encodeInteger(_ value: Int, forKey key: ArchiveKey) {
        encode(value, forKey: key.rawValue)
    }

    /// Writes a flag under a key only when it is set, as the model compiler does.
    @nonobjc final func encodeFlag(_ flag: Bool, forKey key: ArchiveKey) {
        if flag { encode(true, forKey: key.rawValue) }
    }

    /// Writes a flag under a key whether or not it is set.
    @nonobjc final func encodeBool(_ flag: Bool, forKey key: ArchiveKey) {
        encode(flag, forKey: key.rawValue)
    }

    /// The flag under a key; false when absent.
    @nonobjc final func decodeFlag(_ key: ArchiveKey) -> Bool {
        decodeBool(forKey: key.rawValue)
    }

    /// The integer under a key; zero when absent.
    @nonobjc final func decodeInteger(_ key: ArchiveKey) -> Int {
        decodeInteger(forKey: key.rawValue)
    }

    /// Whether anything is written under a key.
    @nonobjc final func contains(_ key: ArchiveKey) -> Bool {
        containsValue(forKey: key.rawValue)
    }

    /// The object under a key, if it is one of the classes (or a subclass of one) and has the type.
    @nonobjc final func decodeObject<T>(_ key: ArchiveKey, as type: T.Type, classes: [AnyClass]) -> T? {
        decodeObject(of: classes, forKey: key.rawValue) as? T
    }

    /// The string under a key.
    @nonobjc final func decodeString(_ key: ArchiveKey) -> String? {
        decodeObject(key, as: String.self, classes: [NSString.self])
    }

    /// The property list value (user info, a default value) under a key.
    @nonobjc final func decodePropertyList(_ key: ArchiveKey) -> Any? {
        decodeObject(key, as: Any.self, classes: NSCoder.propertyListClasses)
    }

    /// The predicate under a key.
    @nonobjc final func decodePredicate(_ key: ArchiveKey) -> NSPredicate? {
        decodeObject(key, as: NSPredicate.self, classes: [NSPredicate.self] + NSCoder.propertyListClasses)
    }

    /// The expression under a key.
    @nonobjc final func decodeExpression(_ key: ArchiveKey) -> NSExpression? {
        decodeObject(key, as: NSExpression.self, classes: [NSExpression.self] + NSCoder.propertyListClasses)
    }

    /// The description objects under a key: an entity, property or index, or a collection of them.
    @nonobjc final func decodeDescriptions<T>(_ key: ArchiveKey, as type: T.Type) -> T? {
        decodeObject(key, as: type, classes: NSCoder.descriptionClasses)
    }

    // A whole-collection cast such as `as? [String: NSEntityDescription]` looks the element class up
    // by name, which finds another framework's class when two of that name are loaded; casting each
    // element uses this framework's class.

    /// The description objects of an archived array under a key, each of the type.
    @nonobjc final func decodeDescriptionArray<T>(_ key: ArchiveKey, of type: T.Type) -> [T]? {
        guard let array = decodeDescriptions(key, as: NSArray.self) else { return nil }
        return array.compactMap { $0 as? T }
    }

    /// The description objects of an archived dictionary under a key, by name, each of the type.
    @nonobjc final func decodeDescriptionDictionary<T>(_ key: ArchiveKey, of type: T.Type) -> [String: T]? {
        guard let dictionary = decodeDescriptions(key, as: NSDictionary.self) else { return nil }
        var result: [String: T] = [:]
        for (name, value) in dictionary {
            if let name = name as? String, let value = value as? T { result[name] = value }
        }
        return result
    }

    /// A fetch request under a key. Swift casts to the generic NSFetchRequest also look the class
    /// up by name, so the request is recognized as a store request that answers to -entityName.
    @nonobjc final func decodeFetchRequest(_ key: ArchiveKey) -> NSFetchRequest<any NSFetchRequestResult>? {
        NSCoder.fetchRequest(decodeDescriptions(key, as: NSPersistentStoreRequest.self))
    }

    /// The fetch requests of an archived dictionary under a key, by name.
    @nonobjc final func decodeFetchRequestDictionary(_ key: ArchiveKey) -> [String: NSFetchRequest<any NSFetchRequestResult>]? {
        decodeDescriptionDictionary(key, of: NSPersistentStoreRequest.self)?.compactMapValues { NSCoder.fetchRequest($0) }
    }

    /// A store request as a fetch request, when it is one.
    @nonobjc private static func fetchRequest(_ request: NSPersistentStoreRequest?) -> NSFetchRequest<any NSFetchRequestResult>? {
        guard let request, request.requestType == .fetchRequestType else { return nil }
        return unsafeDowncast(request, to: NSFetchRequest<any NSFetchRequestResult>.self)
    }

    /// The classes a model's archive is made of. Fetch requests are allowed as store requests, the
    /// generic class being looked up by name.
    @nonobjc static var descriptionClasses: [AnyClass] {
        [NSManagedObjectModel.self, NSEntityDescription.self, NSPropertyDescription.self, NSFetchIndexDescription.self,
         NSFetchIndexElementDescription.self, NSPersistentStoreRequest.self, NSPredicate.self, NSExpression.self,
         NSSortDescriptor.self, NSMappingModel.self, NSEntityMapping.self, NSPropertyMapping.self] + propertyListClasses
    }
}

// The fetch request, a generic class, is implemented in Objective-C (Constants.m); its NSCoding
// methods call these, so that its keys too come from `ArchiveKey`.

/// Archives a fetch request's entity, predicates, sorting, limits, result type and flags.
@_cdecl("CDEncodeFetchRequest")
func encodeFetchRequest(_ request: NSFetchRequest<any NSFetchRequestResult>, _ coder: NSCoder) {
    coder.encodeObject(request.entity, forKey: .entity)
    coder.encodeObject(request.entityName, forKey: .requestEntityName)
    coder.encodeObject(request.predicate, forKey: .predicate)
    coder.encodeObject(request.sortDescriptors.map { $0 as NSArray }, forKey: .sortDescriptors)
    coder.encodeInteger(Int(request.fetchLimit), forKey: .fetchLimit)
    coder.encodeInteger(Int(request.fetchOffset), forKey: .fetchOffset)
    coder.encodeInteger(Int(request.fetchBatchSize), forKey: .fetchBatchSize)
    coder.encodeInteger(Int(request.resultType.rawValue), forKey: .resultType)
    coder.encodeObject(request.havingPredicate, forKey: .havingPredicate)
    coder.encodeObject(request.relationshipKeyPathsForPrefetching.map { $0 as NSArray }, forKey: .prefetchingKeyPaths)
    coder.encodeObject(request.propertiesToFetch.map { $0 as NSArray }, forKey: .propertiesToFetch)
    coder.encodeObject(request.propertiesToGroupBy.map { $0 as NSArray }, forKey: .propertiesToGroupBy)
    coder.encodeBool(request.includesSubentities, forKey: .includesSubentities)
    coder.encodeBool(request.includesPropertyValues, forKey: .includesPropertyValues)
    coder.encodeBool(request.returnsObjectsAsFaults, forKey: .returnsObjectsAsFaults)
    coder.encodeBool(request.includesPendingChanges, forKey: .includesPendingChanges)
    coder.encodeFlag(request.returnsDistinctResults, forKey: .returnsDistinctResults)
    coder.encodeFlag(request.shouldRefreshRefetchedObjects, forKey: .shouldRefreshRefetchedObjects)
}

/// Reads into a new fetch request what `encodeFetchRequest` archives; flags not in the archive keep
/// the values a new request has.
@_cdecl("CDDecodeFetchRequest")
func decodeFetchRequest(_ request: NSFetchRequest<any NSFetchRequestResult>, _ coder: NSCoder) {
    if let entity = coder.decodeDescriptions(.entity, as: NSEntityDescription.self) {
        request.entity = entity
    } else if let name = coder.decodeString(.requestEntityName) {
        request.setValue(name, forKey: "_namedEntity")
    }
    request.predicate = coder.decodePredicate(.predicate)
    request.sortDescriptors = coder.decodeDescriptionArray(.sortDescriptors, of: NSSortDescriptor.self)
    request.fetchLimit = UInt(clamping: coder.decodeInteger(.fetchLimit))
    request.fetchOffset = UInt(clamping: coder.decodeInteger(.fetchOffset))
    request.fetchBatchSize = UInt(clamping: coder.decodeInteger(.fetchBatchSize))
    request.resultType = NSFetchRequestResultType(rawValue: UInt(clamping: coder.decodeInteger(.resultType)))
    request.havingPredicate = coder.decodePredicate(.havingPredicate)
    request.relationshipKeyPathsForPrefetching = coder.decodePropertyList(.prefetchingKeyPaths) as? [String]
    request.propertiesToFetch = coder.decodeDescriptionArray(.propertiesToFetch, of: Any.self)
    request.propertiesToGroupBy = coder.decodeDescriptionArray(.propertiesToGroupBy, of: Any.self)
    for (key, path) in [(ArchiveKey.includesSubentities, "includesSubentities"), (.includesPropertyValues, "includesPropertyValues"),
                        (.returnsObjectsAsFaults, "returnsObjectsAsFaults"), (.includesPendingChanges, "includesPendingChanges")]
    where coder.contains(key) {
        request.setValue(coder.decodeFlag(key), forKey: path)
    }
    request.returnsDistinctResults = coder.decodeFlag(.returnsDistinctResults)
    request.shouldRefreshRefetchedObjects = coder.decodeFlag(.shouldRefreshRefetchedObjects)
}

extension NSKeyedUnarchiver {
    /// Reads the model and mapping classes' archived names as this framework's classes: when two
    /// frameworks of these class names are loaded, looking a name up could find the other one.
    @nonobjc final func useFrameworkClasses() {
        let classes: [AnyClass] = [
            NSManagedObjectModel.self, NSEntityDescription.self, NSPropertyDescription.self, NSAttributeDescription.self,
            NSRelationshipDescription.self, NSFetchedPropertyDescription.self, NSExpressionDescription.self,
            NSDerivedAttributeDescription.self, NSCompositeAttributeDescription.self, NSFetchIndexDescription.self,
            NSFetchIndexElementDescription.self, NSFetchRequestExpression.self, NSMappingModel.self, NSEntityMapping.self,
            NSPropertyMapping.self, object_getClass(makeFetchRequest("")) ?? NSPersistentStoreRequest.self,
        ]
        for cls in classes { setClass(cls, forClassName: NSStringFromClass(cls)) }
    }
}
