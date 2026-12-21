// The layout of an archived model, in one place: the keys each description
// is encoded under and the shapes of their values. The model compiler
// writes a .mom file with this layout, NSKeyedArchiver archives of the
// system framework's descriptions use it too, and both the archive reader
// here and the framework's NSCoding methods read and write it. The layout
// was taken from the keys and values of archives the system framework and
// its model compiler write, read back as property lists.

/// The keys of an archived model and its descriptions.
public enum ArchiveKey: String, CaseIterable, Sendable {
    // NSManagedObjectModel
    /// The entities, a dictionary keyed by name.
    case entities = "NSEntities"
    /// The configurations, a dictionary of entity sets keyed by name.
    case configurations = "NSConfigurations"
    /// The fetch request templates, a dictionary keyed by name.
    case fetchRequestTemplates = "NSFetchRequestTemplates"
    /// The version identifiers, a set.
    case versionIdentifiers = "NSVersionIdentifiers"
    /// The localization dictionary; the system framework leaves it out of its archives.
    case localizationDictionary = "CDLocalizationDictionary"

    // NSEntityDescription
    /// The entity's name.
    case entityName = "NSEntityName"
    /// The name of the class of the entity's objects.
    case className = "NSClassNameForEntity"
    /// Whether the entity is abstract; written only when true.
    case isAbstract = "NSIsAbstract"
    /// The entity's own properties, a dictionary keyed by name.
    case properties = "NSProperties"
    /// The names of the entity's own properties in order, which a dictionary does not keep.
    case propertyOrder = "CDPropertyOrder"
    /// The subentities, a dictionary keyed by name.
    case subentities = "NSSubentities"
    /// The superentity, or null.
    case superentity = "NSSuperentity"
    /// The model the entity or description belongs to.
    case managedObjectModel = "NSManagedObjectModel"
    /// The fetch indexes, an array.
    case fetchIndexes = "NSFetchIndexDescriptions"
    /// The uniqueness constraints, an array of arrays of property names.
    case uniquenessConstraints = "NSUniqueTuples"
    /// The compound indexes, an array of arrays.
    case compoundIndexes = "NSCompoundIndexes"
    /// The expression of the display name in Spotlight.
    case spotlightDisplayName = "CDCoreSpotlightDisplayNameExpression"

    // Shared by entities and properties
    /// The application's information, a dictionary.
    case userInfo = "NSUserInfo"
    /// The version hash modifier string.
    case versionHashModifier = "NSVersionHashModifier"
    /// The name in the previous model version; a property writes its own name when it has none.
    case renamingIdentifier = "NSRenamingIdentifier"
    /// The entity a property or index belongs to.
    case entity = "NSEntity"

    // NSPropertyDescription
    /// The property's name.
    case propertyName = "NSPropertyName"
    /// Whether the property is optional; written only when true.
    case isOptional = "NSIsOptional"
    /// Whether the property is transient; written only when true.
    case isTransient = "NSIsTransient"
    /// Whether the property is indexed by Spotlight; written only when true.
    case indexedBySpotlight = "NSIndexedBySpotlight"
    /// Whether the property is indexed; written only when true.
    case isIndexed = "CDIsIndexed"
    /// Whether the property is stored in the external record; written only when true.
    case storedInExternalRecord = "CDStoredInExternalRecord"
    /// The validation predicates, an array.
    case validationPredicates = "CDValidationPredicates"
    /// The validation warnings, an array as long as the predicates.
    case validationWarnings = "CDValidationWarnings"

    // NSAttributeDescription
    /// The attribute type code.
    case attributeType = "NSAttributeType"
    /// The value class name, the type's class when none was set.
    case attributeValueClassName = "NSAttributeValueClassName"
    /// The default value object, or null.
    case defaultValue = "NSDefaultValue"
    /// The value transformer name, or null.
    case valueTransformerName = "NSValueTransformerName"
    /// Whether binary data may be stored outside the store; written only when true.
    case allowsExternalBinaryDataStorage = "CDAllowsExternalBinaryDataStorage"
    /// Whether the value is kept in history on deletion; written only when true.
    case preservesValueInHistoryOnDeletion = "CDPreservesValueInHistoryOnDeletion"
    /// Whether the value is encrypted in CloudKit; written only when true.
    case allowsCloudEncryption = "CDAllowsCloudEncryption"
    /// A derived attribute's expression.
    case derivationExpression = "NSDerivationExpression"
    /// A composite attribute's elements, an array.
    case compositeElements = "NSCompositeElements"

    // NSRelationshipDescription
    /// The destination entity.
    case destinationEntity = "NSDestinationEntity"
    /// The destination entity's name.
    case destinationEntityName = "_NSDestinationEntityName"
    /// The inverse relationship.
    case inverseRelationship = "NSInverseRelationship"
    /// The inverse relationship's name.
    case inverseRelationshipName = "_NSInverseRelationshipName"
    /// The minimum count.
    case minCount = "NSMinCount"
    /// The maximum count; 0 for no limit.
    case maxCount = "NSMaxCount"
    /// The delete rule code.
    case deleteRule = "NSDeleteRule"
    /// Whether the relationship is ordered; written only when true.
    case isOrdered = "NSIsOrdered"

    // NSFetchedPropertyDescription and NSExpressionDescription
    /// A fetched property's fetch request.
    case fetchRequest = "NSFetchRequest"
    /// The name of the entity the fetched property's request fetches.
    case fetchRequestEntityName = "_NSFetchRequestEntityName"
    /// An expression description's expression.
    case expression = "NSExpression"
    /// An expression description's result type code.
    case expressionResultType = "NSExpressionType"

    // NSFetchIndexDescription and NSFetchIndexElementDescription
    /// The index's name.
    case indexName = "NSIndexName"
    /// The index's elements, an array.
    case indexElements = "NSIndexElements"
    /// The partial index predicate, or null.
    case partialIndexPredicate = "NSPartialIndexPredicate"
    /// The index an element belongs to.
    case fetchIndex = "NSFetchIndexDescription"
    /// Whether an element is ascending.
    case ascending = "NSAscending"
    /// An element's collation type code.
    case collationType = "NSFetchIndexElementType"

    // NSFetchRequest; its entity is under `entity`
    /// The name of the entity a request was made for, when it has no entity description yet.
    case requestEntityName = "CDEntityName"
    /// The predicate, or null.
    case predicate = "NSPredicate"
    /// The sort descriptors, an array or null.
    case sortDescriptors = "NSSortDescriptors"
    /// The fetch limit.
    case fetchLimit = "NSFetchLimit"
    /// The fetch offset.
    case fetchOffset = "NSFetchOffset"
    /// The batch size.
    case fetchBatchSize = "NSBatchSize"
    /// The result type code.
    case resultType = "NSResultType"
    /// The having predicate, or null.
    case havingPredicate = "NSHavingPredicate"
    /// The relationship key paths to prefetch, an array or null.
    case prefetchingKeyPaths = "NSRelationshipKeyPathsForPrefetching"
    /// The properties to fetch, an array or null.
    case propertiesToFetch = "NSValuesToFetch"
    /// The properties to group by, an array or null.
    case propertiesToGroupBy = "NSValuesToGroupBy"
    /// Whether subentities are fetched; true when absent.
    case includesSubentities = "CDIncludesSubentities"
    /// Whether property values are fetched; true when absent.
    case includesPropertyValues = "CDIncludesPropertyValues"
    /// Whether objects are returned as faults; true when absent.
    case returnsObjectsAsFaults = "CDReturnsObjectsAsFaults"
    /// Whether unsaved changes are included; true when absent.
    case includesPendingChanges = "CDIncludesPendingChanges"
    /// Whether dictionary results are distinct.
    case returnsDistinctResults = "CDReturnsDistinctResults"
    /// Whether refetched objects are refreshed.
    case shouldRefreshRefetchedObjects = "CDShouldRefreshRefetchedObjects"

    // NSFetchRequestExpression
    /// The expression that gives the fetch request.
    case requestExpression = "NSFRExpression"
    /// The expression that gives the context.
    case contextExpression = "NSMOCExpression"
    /// Whether the expression gives only a count.
    case countOnly = "NSCountOnlyFlag"

    // NSMappingModel, NSEntityMapping and NSPropertyMapping; mappings use `userInfo` too
    /// The entity mappings, an array.
    case entityMappings = "NSEntityMappings"
    /// The entity mappings by name, a dictionary.
    case entityMappingsByName = "NSEntityMappingsByName"
    /// An entity mapping's name.
    case mappingName = "NSMappingName"
    /// An entity mapping's type code.
    case mappingType = "NSMappingType"
    /// The source entity's name.
    case mappingSourceName = "NSSourceEntityName"
    /// The source entity's version hash.
    case sourceEntityVersionHash = "NSSourceEntityVersionHash"
    /// The destination entity's name.
    case mappingDestinationName = "NSDestinationEntityName"
    /// The destination entity's version hash.
    case destinationEntityVersionHash = "NSDestinationEntityVersionHash"
    /// The expression that gives the source instances.
    case sourceExpression = "NSSourceExpression"
    /// The name of the migration policy class.
    case migrationPolicyClassName = "NSEntityMigrationPolicyClassName"
    /// The attribute mappings, an array.
    case attributeMappings = "NSAttributeMappings"
    /// The relationship mappings, an array.
    case relationshipMappings = "NSRelationshipMappings"
    /// A property mapping's destination property name.
    case destinationPropertyName = "NSDestinationPropertyName"
    /// A property mapping's value expression.
    case valueExpression = "NSValueExpression"

    // NSPersistentHistoryToken
    /// The last transaction number of each store, by store identifier.
    case historyTokenNumbers = "CDHistoryTokenNumbers"

    // NSManagedObjectContext
    /// The concurrency type code.
    case concurrencyType = "NSConcurrencyType"
    /// The staleness interval.
    case stalenessInterval = "NSFetchTimestamp"
    /// Whether deletes propagate at the end of the event.
    case propagatesDeletes = "NSPropagatesDeleted"
    /// Whether registered objects are retained.
    case retainsRegisteredObjects = "NSRetainsRegisteredObjects"
    /// The merge policy type code; the system framework archives a policy object instead.
    case mergePolicyType = "CDMergePolicyType"
}

/// How values are shaped in an archived model.
public enum ArchiveLayout {
    /// The renaming identifier a property is archived with: its own name when it has none.
    public static func archivedRenamingIdentifier(_ identifier: String?, name: String) -> String {
        identifier ?? name
    }

    /// The renaming identifier an archived property has: none when the archive repeats its name.
    public static func renamingIdentifier(archived: String?, name: String) -> String? {
        archived == name ? nil : archived
    }

    /// The name of the class of an attribute type's values, which is archived when no other was set;
    /// nil for types whose class is not fixed.
    public static func valueClassName(forAttributeType code: UInt) -> String? {
        switch AttributeKind(code: code) {
        case .integer16, .integer32, .integer64, .double, .float, .boolean: return "NSNumber"
        case .decimal: return "NSDecimalNumber"
        case .string: return "NSString"
        case .date: return "NSDate"
        case .binaryData: return "NSData"
        case .uuid: return "NSUUID"
        case .uri: return "NSURL"
        case .objectID: return "NSManagedObjectID"
        default: return nil
        }
    }

    /// The value class name an archived attribute was given: none when the archive holds its type's class.
    public static func explicitValueClassName(archived: String?, attributeType code: UInt) -> String? {
        archived == valueClassName(forAttributeType: code) ? nil : archived
    }

    /// The delete rule an archived code names; nullify for an unknown code.
    public static func deleteRule(code: Int64) -> DeleteRule {
        DeleteRule(rawValue: UInt(clamping: code)) ?? .nullify
    }
}
