import Foundation
import CoreDataPrivate
import CoreModel

// Requests a program makes, run by the engine. Predicates and sort descriptors
// the store can evaluate become CoreModel's; the rest are evaluated by
// Foundation over the objects, through key-value coding.

/// The engine's fetch for a fetch request.
enum FetchPlans {
    typealias Predicate = CoreModel.FetchRequest.Predicate

    /// The engine request for a fetch request run in a context.
    static func request(_ request: NSFetchRequest<any NSFetchRequestResult>, in context: NSManagedObjectContext) -> ObjectFetchRequest {
        guard let entityName = request.entityName else {
            raiseException(.invalidArgumentException, "A fetch request needs an entity name to be run.")
        }
        let model = context.engineContext?.model ?? ManagedModel()
        guard model.entity(named: entityName) != nil else {
            raiseException(.invalidArgumentException, "The model of the context has no entity named '\(entityName)'.")
        }
        var plan = ObjectFetchRequest(entityName: entityName)
        if let predicate = request.predicate {
            let (stored, exact) = storePredicate(predicate, entity: entityName, model: model)
            plan.predicate = stored
            if !exact { plan.filter = filter(predicate, in: context) }
        }
        if let descriptors = request.sortDescriptors, !descriptors.isEmpty {
            let stored = descriptors.compactMap { storeSort($0, entity: entityName, model: model) }
            if stored.count == descriptors.count {
                plan.sortDescriptors = stored
            } else {
                plan.sortComparator = comparator(descriptors, in: context)
            }
        }
        plan.fetchLimit = Int(request.fetchLimit)
        plan.fetchOffset = Int(request.fetchOffset)
        plan.resultType = FetchResultType(rawValue: request.resultType.rawValue) ?? .managedObject
        plan.includesPendingChanges = request.includesPendingChanges
        plan.includesSubentities = request.includesSubentities
        plan.returnsDistinctResults = request.returnsDistinctResults
        plan.returnsObjectsAsFaults = request.returnsObjectsAsFaults
        plan.fetchBatchSize = Int(request.fetchBatchSize)
        plan.propertiesToFetch = (request.propertiesToFetch ?? []).compactMap { item in
            switch item {
            case let name as String: return name
            case let property as NSPropertyDescription: return property.name
            default: return nil
            }
        }
        return plan
    }

    /// A predicate the store evaluates, and whether it is the whole condition; when it is not,
    /// the returned predicate (if any) is a necessary part of it.
    static func storePredicate(_ predicate: NSPredicate, entity: String, model: ManagedModel) -> (Predicate?, Bool) {
        switch predicate {
        case let compound as NSCompoundPredicate:
            let parts = (compound.subpredicates as? [NSPredicate] ?? []).map { storePredicate($0, entity: entity, model: model) }
            switch compound.compoundPredicateType {
            case .and:
                let stored = parts.compactMap(\.0)
                let exact = parts.allSatisfy { $0.1 && $0.0 != nil }
                return (stored.isEmpty ? nil : .compound(.and(stored)), exact)
            case .or:
                guard parts.allSatisfy({ $0.1 && $0.0 != nil }) else { return (nil, false) }
                return (.compound(.or(parts.compactMap(\.0))), true)
            case .not:
                guard parts.count == 1, let only = parts[0].0, parts[0].1 else { return (nil, false) }
                return (.compound(.not(only)), true)
            @unknown default:
                return (nil, false)
            }
        case let comparison as NSComparisonPredicate:
            guard let stored = storeComparison(comparison, entity: entity, model: model) else { return (nil, false) }
            return (stored, true)
        default:
            switch predicate.predicateFormat {
            case "TRUEPREDICATE": return (.value(true), true)
            case "FALSEPREDICATE": return (.value(false), true)
            default: return (nil, false)
            }
        }
    }

    /// A comparison of an attribute with a constant, as the store evaluates it.
    private static func storeComparison(_ comparison: NSComparisonPredicate, entity: String, model: ManagedModel) -> Predicate? {
        guard comparison.comparisonPredicateModifier == .direct,
              comparison.leftExpression.expressionType == .keyPath,
              comparison.rightExpression.expressionType == .constantValue else { return nil }
        let key = comparison.leftExpression.keyPath
        guard !key.contains("."), let attribute = model.property(named: key, in: entity)?.attribute,
              attribute.kind != .transformable, attribute.kind != .undefined else { return nil }
        var options: Set<Predicate.Comparison.Option> = []
        let given = comparison.options
        guard given.subtracting([.caseInsensitive]).isEmpty else { return nil }
        if given.contains(.caseInsensitive) { options.insert(.caseInsensitive) }
        let constant = comparison.rightExpression.constantValue
        let keyPath = Predicate.Expression.keyPath(PredicateKeyPath(rawValue: key))

        func compare(_ type: Predicate.Comparison.Operator, _ object: Any?) -> Predicate? {
            guard let value = AttributeObjects.constant(object, attribute: attribute) else { return nil }
            if value == .null, type != .equalTo, type != .notEqualTo { return nil }
            return .comparison(.init(left: keyPath, right: .attribute(value), type: type, options: options))
        }
        let isString = attribute.kind == .string
        switch comparison.predicateOperatorType {
        case .lessThan: return compare(.lessThan, constant)
        case .lessThanOrEqualTo: return compare(.lessThanOrEqualTo, constant)
        case .greaterThan: return compare(.greaterThan, constant)
        case .greaterThanOrEqualTo: return compare(.greaterThanOrEqualTo, constant)
        case .equalTo: return compare(.equalTo, constant)
        case .notEqualTo: return compare(.notEqualTo, constant)
        case .beginsWith where isString: return compare(.beginsWith, constant)
        case .endsWith where isString: return compare(.endsWith, constant)
        case .contains where isString: return compare(.contains, constant)
        case .like where isString: return compare(.like, constant)
        case .in:
            let items: [Any]
            switch constant {
            case let array as NSArray: items = array as [AnyObject]
            case let set as NSSet: items = set.allObjects
            case let ordered as NSOrderedSet: items = ordered.array
            default: return nil
            }
            let parts = items.map { compare(.equalTo, $0) }
            guard !parts.contains(where: { $0 == nil }) else { return nil }
            return parts.isEmpty ? .value(false) : .compound(.or(parts.compactMap { $0 }))
        case .between:
            guard let bounds = constant as? NSArray, bounds.count == 2,
                  let lower = compare(.greaterThanOrEqualTo, bounds[0]),
                  let upper = compare(.lessThanOrEqualTo, bounds[1]) else { return nil }
            return .compound(.and([lower, upper]))
        default:
            return nil
        }
    }

    /// A sort the store performs: by an attribute, compared as values are.
    static func storeSort(_ descriptor: NSSortDescriptor, entity: String, model: ManagedModel) -> CoreModel.FetchRequest.SortDescriptor? {
        // A descriptor made with a comparator block has no selector; only plain comparison is the store's.
        guard let key = descriptor.key, !key.contains("."), descriptor.selector == #selector(NSString.compare(_:)),
              let attribute = model.property(named: key, in: entity)?.attribute,
              attribute.kind != .transformable, attribute.kind != .undefined else { return nil }
        return .init(property: PropertyKey(rawValue: key), ascending: descriptor.ascending)
    }

    /// A condition Foundation evaluates on the object a program sees.
    static func filter(_ predicate: NSPredicate, in context: NSManagedObjectContext) -> (ManagedObject) -> Bool {
        { [unowned context] object in predicate.evaluate(with: context.owner(for: object)) }
    }

    /// An order Foundation's sort descriptors give the objects a program sees.
    static func comparator(_ descriptors: [NSSortDescriptor], in context: NSManagedObjectContext) -> (ManagedObject, ManagedObject) -> Bool {
        { [unowned context] lhs, rhs in
            let left = context.owner(for: lhs), right = context.owner(for: rhs)
            for descriptor in descriptors {
                switch descriptor.compare(left, to: right) {
                case .orderedAscending: return true
                case .orderedDescending: return false
                case .orderedSame: continue
                }
            }
            return false
        }
    }
}

/// Requests of other kinds run through `executeRequest:error:`.
enum BatchExecution {
    @_silgen_name("CDMakeAsynchronousFetchResult")
    private static func makeAsynchronousFetchResult(_ request: NSAsynchronousFetchRequest<any NSFetchRequestResult>, _ objects: NSArray?) -> NSAsynchronousFetchResult<any NSFetchRequestResult>

    static func execute(_ request: NSPersistentStoreRequest, in context: NSManagedObjectContext) throws -> NSPersistentStoreResult {
        guard let engine = context.engineContext else {
            raiseException(.internalInconsistencyException, "The context has neither a coordinator nor a parent.")
        }
        // Generic classes are told apart by what they answer to, not by a cast, which compares
        // class objects that a process can hold two of when another copy of the framework is loaded.
        if request.requestType == .fetchRequestType, !request.responds(to: NSSelectorFromString("completionBlock")) {
            let fetch = unsafeBitCast(request, to: NSFetchRequest<any NSFetchRequestResult>.self)
            let objects = try context.__execute(fetch)
            let wrapper = NSAsynchronousFetchRequest(fetchRequest: fetch, completionBlock: nil)
            let result = makeAsynchronousFetchResult(wrapper, objects as NSArray)
            result.storedContext = context
            return result
        }
        switch request {
        case _ where request.requestType == .fetchRequestType:
            let asynchronous = unsafeBitCast(request, to: NSAsynchronousFetchRequest<any NSFetchRequestResult>.self)
            var failure: Error?
            var objects: [Any]?
            do { objects = try context.__execute(asynchronous.fetchRequest) } catch { failure = error }
            let result = makeAsynchronousFetchResult(asynchronous, objects as NSArray?)
            result.storedContext = context
            result.storedError = failure
            asynchronous.completionBlock?(result)
            return result
        case let save as NSSaveChangesRequest:
            _ = save
            try context.save()
            return NSPersistentStoreResult()
        case let update as NSBatchUpdateRequest:
            let model = engine.model
            var values: [String: AttributeValue] = [:]
            for (key, value) in update.propertiesToUpdate ?? [:] {
                let name: String
                switch key.base {
                case let text as String: name = text
                case let property as NSPropertyDescription: name = property.name
                default: continue
                }
                guard let attribute = model.property(named: name, in: update.entityName)?.attribute else {
                    raiseException(.invalidArgumentException, "Unknown property '\(name)' for entity \(update.entityName)")
                }
                let object = (value as? NSExpression).map { $0.expressionValue(with: nil, context: nil) } ?? value
                guard let stored = AttributeObjects.value(object, attribute: attribute) else {
                    raiseException(.invalidArgumentException, "Unacceptable value for attribute '\(name)'")
                }
                values[name] = stored
            }
            let predicate = try batchPredicate(update.predicate, entity: update.entityName, model: model)
            var plan = BatchUpdateRequest(entityName: update.entityName, predicate: predicate, propertiesToUpdate: values)
            plan.resultType = BatchResultType(rawValue: update.resultType.rawValue) ?? .statusOnly
            plan.includesSubentities = update.includesSubentities
            let outcome = try translatingErrors { try engine.execute(plan) }
            let result = blankInstance(of: NSBatchUpdateResult.self)
            result.storedResultType = update.resultType
            result.storedResult = resultObject(outcome, context: context)
            return result
        case let delete as NSBatchDeleteRequest:
            let target: BatchDeleteRequest.Target
            if let ids = delete.deletedObjectIDs {
                target = .objectIDs(ids.map(\.engineID))
            } else {
                let fetch = delete.fetchRequest
                guard let entityName = fetch.entityName else {
                    raiseException(.invalidArgumentException, "A batch delete's fetch request must have an entity.")
                }
                target = .matching(entityName: entityName, predicate: try batchPredicate(fetch.predicate, entity: entityName, model: engine.model))
            }
            let plan = BatchDeleteRequest(target, resultType: BatchResultType(rawValue: delete.resultType.rawValue) ?? .statusOnly)
            let outcome = try translatingErrors { try engine.execute(plan) }
            let result = blankInstance(of: NSBatchDeleteResult.self)
            result.storedResultType = delete.resultType
            result.storedResult = resultObject(outcome, context: context)
            return result
        case let insert as NSBatchInsertRequest:
            return try batchInsert(insert, in: context)
        case _ where request.requestType.rawValue == 11:
            // QUIRK: with no store syncing with CloudKit there are no events, and the result is an
            // empty array whatever the result type, counts included. Observed on macOS 27 by running
            // event requests of both result types in a container without CloudKit stores; pinned by
            // Tests/Remaining.swift.
            let events = unsafeBitCast(request, to: NSPersistentCloudKitContainerEventRequest.self)
            let result = blankInstance(of: NSPersistentCloudKitContainerEventResult.self)
            result.storedResultType = events.resultType
            result.storedResult = [Any]()
            return result
        case _ where request.requestType.rawValue == 8:
            return try HistoryExecution.execute(unsafeBitCast(request, to: NSPersistentHistoryChangeRequest.self), in: context)
        default:
            raiseException(.invalidArgumentException, "Unsupported request type \(type(of: request))")
        }
    }

    /// The store predicate of a batch request, which must be one the store can evaluate.
    private static func batchPredicate(_ predicate: NSPredicate?, entity: String, model: ManagedModel) throws -> CoreModel.FetchRequest.Predicate? {
        guard let predicate else { return nil }
        let (stored, exact) = FetchPlans.storePredicate(predicate, entity: entity, model: model)
        guard exact else {
            throw NSError(domain: NSCocoaErrorDomain, code: NSPersistentStoreOperationError,
                          userInfo: [NSLocalizedDescriptionKey: "The predicate \(predicate) cannot be evaluated by the store."])
        }
        return stored
    }

    /// The object a batch result holds, as its result type asks.
    private static func resultObject(_ outcome: BatchResult, context: NSManagedObjectContext) -> Any {
        switch outcome {
        case .status(let flag): return NSNumber(value: flag)
        case .count(let count): return NSNumber(value: count)
        case .objectIDs(let ids): return ids.map(context.objectID(for:))
        }
    }

    /// Inserts the objects of a batch insert through a context of their own, saved once.
    private static func batchInsert(_ request: NSBatchInsertRequest, in context: NSManagedObjectContext) throws -> NSPersistentStoreResult {
        guard let coordinator = context.persistentStoreCoordinator,
              let entity = request.entity ?? coordinator.entityDescription(named: request.entityName) else {
            raiseException(.invalidArgumentException, "No entity named '\(request.entityName)' for a batch insert.")
        }
        let scratch = NSManagedObjectContext(concurrencyType: .privateQueueConcurrencyType)
        scratch.persistentStoreCoordinator = coordinator
        scratch.announcesSaves = false
        var inserted: [NSManagedObject] = []
        var failure: Error?
        scratch.performAndWait {
            func add(_ values: [String: Any]) {
                let object = NSManagedObject(entity: entity, insertInto: scratch)
                for (key, value) in values { object.setValue(value, forKey: key) }
                inserted.append(object)
            }
            for values in request.objectsToInsert ?? [] { add(values) }
            if let handler = request.dictionaryHandler {
                while true {
                    let values = NSMutableDictionary()
                    if handler(values) { break }
                    add(values as? [String: Any] ?? [:])
                }
            }
            if let handler = request.managedObjectHandler {
                while true {
                    let object = NSManagedObject(entity: entity, insertInto: scratch)
                    if handler(object) {
                        scratch.delete(object)
                        break
                    }
                    inserted.append(object)
                }
            }
            do { try scratch.save() } catch { failure = error }
        }
        if let failure { throw failure }
        let result = blankInstance(of: NSBatchInsertResult.self)
        result.storedResultType = request.resultType
        switch request.resultType {
        case .objectIDs: result.storedResult = inserted.map(\.objectID)
        case .count: result.storedResult = NSNumber(value: inserted.count)
        default: result.storedResult = NSNumber(value: true)
        }
        return result
    }
}
