import Foundation
import CoreDataPrivate

@objc @implementation
extension NSMappingModel {
    @nonobjc final private var storedMappings: [NSEntityMapping] = []

    /// Makes a mapping model with no entity mappings.
    public override init() {
        super.init()
    }

    /// The mapping model in the bundles' resources (the main bundle's when nil) whose entity
    /// mappings match the two models' entities by version hash; nil when there is none.
    @objc(mappingModelFromBundles:forSourceModel:destinationModel:)
    /*not inherited*/ init?(from bundles: [Bundle]?, forSourceModel sourceModel: NSManagedObjectModel?, destinationModel: NSManagedObjectModel?) {
        guard let found = MappingFiles.mappingModel(in: bundles, source: sourceModel, destination: destinationModel) else { return nil }
        super.init()
        storedMappings = found.storedMappings
    }

    // QUIRK: an inferred mapping model names its mappings "IEM_<Kind>_<Entity>": Copy for an
    // unchanged entity, Transform for a changed one, Add for a new one and Remove for one that is
    // gone, and fetches each source entity through the manager. Observed on macOS 27 by inferring
    // mappings between models that add, change, rename and drop entities; pinned by
    // Tests/Migration.swift.
    /// Infers how to migrate between two models: each destination entity and property is matched
    /// to the source one of its renaming identifier, or else of its name.
    @objc(inferredMappingModelForSourceModel:destinationModel:error:)
    class func inferredMappingModel(forSourceModel sourceModel: NSManagedObjectModel, destinationModel: NSManagedObjectModel) throws -> NSMappingModel {
        let model = NSMappingModel()
        model.storedMappings = MappingInference(source: sourceModel, destination: destinationModel).mappings()
        return model
    }

    /// Reads a compiled mapping model (.cdm); nil when the file is missing or is not one.
    @objc(initWithContentsOfURL:)
    init?(contentsOf url: URL?) {
        guard let url, let data = try? Data(contentsOf: url), let unarchiver = try? NSKeyedUnarchiver(forReadingFrom: data) else { return nil }
        unarchiver.requiresSecureCoding = false
        unarchiver.useFrameworkClasses()
        let entries = unarchiver.decodeDescriptionArray(.entityMappings, of: NSEntityMapping.self)
            ?? (unarchiver.decodeObject(forKey: NSKeyedArchiveRootObjectKey) as? NSMappingModel)?.storedMappings
        unarchiver.finishDecoding()
        guard let entries else { return nil }
        super.init()
        storedMappings = entries
    }

    /// The entity mappings, run in order.
    @objc(entityMappings)
    var entityMappings: [NSEntityMapping]! {
        get { storedMappings }
        set { storedMappings = newValue ?? [] }
    }

    /// The entity mappings keyed by name.
    @objc(entityMappingsByName)
    var entityMappingsByName: [String : NSEntityMapping] {
        var byName: [String: NSEntityMapping] = [:]
        for mapping in storedMappings { byName[mapping.name] = mapping }
        return byName
    }
}

extension NSMappingModel {
    /// The mapping model in the bundles' resources whose entity mappings match the two models, as
    /// the class method the header declares, which compiled callers send.
    @objc(mappingModelFromBundles:forSourceModel:destinationModel:)
    class func mappingModel(fromBundles bundles: [Bundle]?, source: NSManagedObjectModel?, destination: NSManagedObjectModel?) -> NSMappingModel? {
        MappingFiles.mappingModel(in: bundles, source: source, destination: destination)
    }

    /// Archives the mappings, as a list and by name.
    @objc(encodeWithCoder:)
    func encode(with coder: NSCoder) {
        coder.encodeObject(storedMappings as NSArray, forKey: .entityMappings)
        coder.encodeObject(entityMappingsByName as NSDictionary, forKey: .entityMappingsByName)
    }

    /// Reads a mapping model archived by -encodeWithCoder:.
    @objc(initWithCoder:)
    convenience init?(coder: NSCoder) {
        self.init()
        storedMappings = coder.decodeDescriptionArray(.entityMappings, of: NSEntityMapping.self) ?? []
    }

    /// Whether every mapping's recorded entity hashes are those of the models' entities.
    @nonobjc final func matches(source: [String: Data], destination: [String: Data]) -> Bool {
        !storedMappings.isEmpty && storedMappings.allSatisfy { mapping in
            if let name = mapping.sourceEntityName, let hash = mapping.sourceEntityVersionHash, source[name] != hash { return false }
            if let name = mapping.destinationEntityName, let hash = mapping.destinationEntityVersionHash, destination[name] != hash { return false }
            return true
        }
    }
}

/// Finding compiled mapping models.
enum MappingFiles {
    /// The first mapping model in the bundles (the main bundle when nil) that matches the models.
    static func mappingModel(in bundles: [Bundle]?, source: NSManagedObjectModel?, destination: NSManagedObjectModel?) -> NSMappingModel? {
        guard let source, let destination else { return nil }
        let sourceHashes = source.entityVersionHashesByName, destinationHashes = destination.entityVersionHashesByName
        for bundle in bundles ?? [Bundle.main] {
            for url in mappingModels(in: bundle) {
                if let found = NSMappingModel(contentsOf: url), found.matches(source: sourceHashes, destination: destinationHashes) { return found }
            }
        }
        return nil
    }

    /// The .cdm files in a bundle's resources.
    static func mappingModels(in bundle: Bundle) -> [URL] {
        guard let resources = bundle.resourceURL,
              let names = try? FileManager.default.contentsOfDirectory(atPath: resources.path) else { return [] }
        return names.sorted().filter { $0.hasSuffix(".cdm") }.map { resources.appendingPathComponent($0) }
    }
}

/// The mappings inferred between two models.
struct MappingInference {
    let source: NSManagedObjectModel
    let destination: NSManagedObjectModel

    /// One mapping a destination entity, in name order, then one to remove each source entity
    /// nothing maps from.
    func mappings() -> [NSEntityMapping] {
        let sources = source.entitiesByName
        let destinations = destination.entities.sorted { ($0.name ?? "") < ($1.name ?? "") }
        var used = Set<String>()
        var names: [String: String] = [:]
        var result: [NSEntityMapping] = []
        for entity in destinations {
            let name = entity.name ?? ""
            let mapping = NSEntityMapping()
            mapping.destinationEntityName = name
            mapping.destinationEntityVersionHash = entity.versionHash
            if let from = sources[entity.renamingIdentifier ?? name] ?? sources[name] {
                used.insert(from.name ?? "")
                let same = from.versionHash == entity.versionHash
                mapping.name = "IEM_\(same ? "Copy" : "Transform")_\(name)"
                mapping.mappingType = same ? .copyEntityMappingType : .transformEntityMappingType
                mapping.sourceEntityName = from.name
                mapping.sourceEntityVersionHash = from.versionHash
                mapping.sourceExpression = MappingInference.fetchExpression(for: from.name ?? "")
                mapping.attributeMappings = attributeMappings(from: from, to: entity)
            } else {
                mapping.name = "IEM_Add_\(name)"
                mapping.mappingType = .addEntityMappingType
            }
            names[name] = mapping.name
            result.append(mapping)
        }
        for (index, entity) in destinations.enumerated() {
            guard let fromName = result[index].sourceEntityName, let from = sources[fromName] else { continue }
            result[index].relationshipMappings = relationshipMappings(from: from, to: entity, mappingNames: names)
        }
        for entity in source.entities.sorted(by: { ($0.name ?? "") < ($1.name ?? "") }) where !used.contains(entity.name ?? "") {
            let mapping = NSEntityMapping()
            mapping.name = "IEM_Remove_\(entity.name ?? "")"
            mapping.mappingType = .removeEntityMappingType
            mapping.sourceEntityName = entity.name
            mapping.sourceEntityVersionHash = entity.versionHash
            result.append(mapping)
        }
        return result
    }

    /// The source property a destination property comes from: the one its renaming identifier
    /// names, or the one of its name.
    private func counterpart<T>(_ property: NSPropertyDescription, in candidates: [String: T]) -> (String, T)? {
        let name = property.renamingIdentifier ?? property.name
        if let found = candidates[name] { return (name, found) }
        return candidates[property.name].map { (property.name, $0) }
    }

    private func attributeMappings(from: NSEntityDescription, to: NSEntityDescription) -> [NSPropertyMapping] {
        to.properties.compactMap { $0 as? NSAttributeDescription }.filter { !$0.isTransient }.map { attribute in
            let mapping = NSPropertyMapping()
            mapping.name = attribute.name
            if let (name, _) = counterpart(attribute, in: from.attributesByName) {
                mapping.valueExpression = NSExpression(forFunction: NSExpression(forVariable: NSMigrationSourceObjectKey),
                                                       selectorName: "valueForKey:", arguments: [NSExpression(forConstantValue: name)])
            }
            return mapping
        }
    }

    private func relationshipMappings(from: NSEntityDescription, to: NSEntityDescription, mappingNames: [String: String]) -> [NSPropertyMapping] {
        to.properties.compactMap { $0 as? NSRelationshipDescription }.filter { !$0.isTransient }.map { relationship in
            let mapping = NSPropertyMapping()
            mapping.name = relationship.name
            if let (name, _) = counterpart(relationship, in: from.relationshipsByName),
               let target = relationship.destinationEntity?.name, let targetMapping = mappingNames[target] {
                let related = NSExpression(forFunction: NSExpression(forVariable: NSMigrationSourceObjectKey),
                                           selectorName: "valueForKey:", arguments: [NSExpression(forConstantValue: name)])
                mapping.valueExpression = NSExpression(forFunction: NSExpression(forVariable: NSMigrationManagerKey),
                                                       selectorName: MigrationSelectors.destinationObjects,
                                                       arguments: [NSExpression(forConstantValue: targetMapping), related])
            }
            return mapping
        }
    }

    /// The expression that fetches every instance of a source entity, not its subentities.
    static func fetchExpression(for entity: String) -> NSExpression {
        let request = NSExpression(forFunction: NSExpression(forVariable: NSMigrationManagerKey),
                                   selectorName: MigrationSelectors.sourceFetchRequest,
                                   arguments: [NSExpression(forConstantValue: entity), NSExpression(forConstantValue: "TRUEPREDICATE")])
        let context = NSExpression(forFunction: NSExpression(forVariable: NSMigrationManagerKey), selectorName: "sourceContext", arguments: [])
        return NSFetchRequestExpression.expression(forFetch: request, context: context, countOnly: false)
    }
}
