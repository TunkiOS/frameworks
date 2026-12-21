import Foundation
import CoreData

// NSCoding of models and descriptions: round trips through NSKeyedArchiver, program subclasses
// that add keys of their own, models the model compiler writes, and archives exchanged with the
// system framework, which the test process also loads.

@objc(CDTTaggedEntity)
final class TaggedEntity: NSEntityDescription {
    var tag = ""

    override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        coder.encode(tag, forKey: "CDTTag")
    }

    required init?(coder: NSCoder) {
        tag = coder.decodeObject(of: NSString.self, forKey: "CDTTag") as String? ?? ""
        super.init(coder: coder)
    }

    override init() {
        super.init()
    }

    /// Its own -initWithCoder: reads its key securely.
    @objc class var supportsSecureCoding: Bool { true }
}

// A subclass of NSAttributeDescription that archives a unit of its own. Swift code compiled
// against this module cannot declare initWithCoder: in such a subclass (the compiler reports the
// required initializer of NSPropertyDescription as missing), so the class is made at run time, as
// an Objective-C subclass would be: both methods call the superclass's and add their own key.

private var unitKey: UInt8 = 0

/// The unit a CDTUnitAttribute carries.
func unit(of attribute: NSAttributeDescription) -> String? {
    objc_getAssociatedObject(attribute, &unitKey) as? String
}

/// Gives a CDTUnitAttribute its unit.
func setUnit(_ unit: String, of attribute: NSAttributeDescription) {
    objc_setAssociatedObject(attribute, &unitKey, unit, .OBJC_ASSOCIATION_COPY)
}

/// The CDTUnitAttribute class, made once.
let unitAttributeClass: AnyClass = {
    typealias Encode = @convention(c) (NSAttributeDescription, Selector, NSCoder) -> Void
    typealias Decode = @convention(c) (Unmanaged<NSAttributeDescription>, Selector, NSCoder) -> Unmanaged<AnyObject>?
    let superclass: AnyClass = NSAttributeDescription.self
    let cls: AnyClass = objc_allocateClassPair(superclass, "CDTUnitAttribute", 0)!
    // The superclass's methods, called as a subclass's call to super reaches them.
    let encodeSelector = #selector(NSCoding.encode(with:)), decodeSelector = NSSelectorFromString("initWithCoder:")
    let superEncode = unsafeBitCast(class_getMethodImplementation(superclass, encodeSelector)!, to: Encode.self)
    let superDecode = unsafeBitCast(class_getMethodImplementation(superclass, decodeSelector)!, to: Decode.self)
    let encode: @convention(block) (NSAttributeDescription, NSCoder) -> Void = { attribute, coder in
        superEncode(attribute, encodeSelector, coder)
        coder.encode(unit(of: attribute), forKey: "CDTUnit")
    }
    let decode: @convention(block) (Unmanaged<NSAttributeDescription>, NSCoder) -> Unmanaged<AnyObject>? = { attribute, coder in
        guard let made = superDecode(attribute, decodeSelector, coder) else { return nil }
        if let unit = coder.decodeObject(of: NSString.self, forKey: "CDTUnit") as String? {
            setUnit(unit, of: made.takeUnretainedValue() as! NSAttributeDescription)
        }
        return made
    }
    class_addMethod(cls, encodeSelector, imp_implementationWithBlock(encode), "v@:@")
    class_addMethod(cls, decodeSelector, imp_implementationWithBlock(decode), "@@:@")
    let secure: @convention(block) (AnyObject) -> Bool = { _ in true }
    class_addMethod(object_getClass(cls), NSSelectorFromString("supportsSecureCoding"), imp_implementationWithBlock(secure), "B@:")
    objc_registerClassPair(cls)
    return cls
}()

/// The classes of the archived model descriptions.
private let archivedClassNames = ["NSManagedObjectModel", "NSEntityDescription", "NSAttributeDescription", "NSRelationshipDescription",
                                  "NSFetchedPropertyDescription", "NSFetchIndexDescription", "NSFetchIndexElementDescription",
                                  "NSFetchRequest", "NSExpressionDescription", "NSDerivedAttributeDescription"]

/// The system framework's class of a name.
private func systemClass(_ name: String) -> AnyClass {
    let handle = dlopen("/System/Library/Frameworks/CoreData.framework/CoreData", RTLD_LAZY)!
    return unsafeBitCast(dlsym(handle, "OBJC_CLASS_$_" + name)!, to: AnyClass.self)
}

/// Reads an archive, making each description of the class a lookup gives for its name.
private func unarchive(_ data: Data, classes lookup: (String) -> AnyClass, renamed: [String] = [], secure: Bool = false) -> Any? {
    let unarchiver = try! NSKeyedUnarchiver(forReadingFrom: data)
    unarchiver.requiresSecureCoding = secure
    for name in archivedClassNames + renamed { unarchiver.setClass(lookup(name), forClassName: name) }
    defer { unarchiver.finishDecoding() }
    if secure {
        return unarchiver.decodeObject(of: [lookup("NSManagedObjectModel")], forKey: NSKeyedArchiveRootObjectKey)
    }
    return unarchiver.decodeObject(forKey: NSKeyedArchiveRootObjectKey)
}

/// A model of this framework's classes with every kind of setting.
private func archivableModel() -> NSManagedObjectModel {
    let entity = TaggedEntity()
    entity.tag = "shelf"
    entity.name = "Shelf"
    entity.managedObjectClassName = "CDTShelf"
    entity.renamingIdentifier = "Rack"
    entity.userInfo = ["color": "red"]
    let label = attribute("label", .string, optional: false)
    label.defaultValue = "Top"
    label.renamingIdentifier = "title"
    let width = (unitAttributeClass as AnyObject).perform(NSSelectorFromString("new"))!.takeRetainedValue() as! NSAttributeDescription
    setUnit("cm", of: width)
    width.name = "width"
    width.attributeType = .doubleAttributeType
    width.preservesValueInHistoryOnDeletion = true
    let items = NSRelationshipDescription()
    items.name = "items"
    items.destinationEntity = entity
    items.inverseRelationship = items
    items.deleteRule = .cascadeDeleteRule
    items.isOrdered = true
    entity.properties = [label, width, items]
    entity.indexes = [NSFetchIndexDescription(name: "byLabel", elements: [NSFetchIndexElementDescription(property: label, collationType: .binary)])]
    entity.uniquenessConstraints = [["label"]]
    let model = NSManagedObjectModel()
    model.entities = [entity]
    model.setEntities([entity], forConfigurationName: "Main")
    let template = ownFetchRequest("Shelf", NSManagedObject.self) as! NSFetchRequest<any NSFetchRequestResult>
    template.predicate = NSPredicate(format: "label == $LABEL")
    template.fetchLimit = 3
    model.setFetchRequestTemplate(template, forName: "ByLabel")
    model.versionIdentifiers = ["1"]
    model.localizationDictionary = ["Entity/Shelf": "Bookshelf"]
    return model
}

private func checkArchivedModel(_ model: NSManagedObjectModel) {
    let shelf = model.entitiesByName["Shelf"]!
    precondition(shelf is TaggedEntity && (shelf as! TaggedEntity).tag == "shelf")
    precondition(shelf.managedObjectClassName == "CDTShelf" && shelf.renamingIdentifier == "Rack")
    precondition(shelf.userInfo?["color"] as? String == "red" && shelf.managedObjectModel === model)
    precondition(shelf.properties.map(\.name) == ["label", "width", "items"])
    let label = shelf.attributesByName["label"]!
    precondition(!label.isOptional && label.defaultValue as? String == "Top" && label.renamingIdentifier == "title")
    precondition(label.entity === shelf)
    let width = shelf.attributesByName["width"]!
    precondition(type(of: width) == unitAttributeClass && unit(of: width) == "cm" && width.attributeType == .doubleAttributeType && width.preservesValueInHistoryOnDeletion)
    precondition(width.renamingIdentifier == nil)
    let items = shelf.relationshipsByName["items"]!
    precondition(items.destinationEntity === shelf && items.inverseRelationship === items && items.isOrdered)
    precondition(items.deleteRule == .cascadeDeleteRule && items.isToMany)
    precondition(shelf.indexes.first?.name == "byLabel" && shelf.indexes.first?.elements.first?.property === label)
    precondition(shelf.uniquenessConstraints as? [[String]] == [["label"]])
    precondition(model.configurations == ["Main"] && model.entities(forConfigurationName: "Main")?.first === shelf)
    let template = model.fetchRequestTemplate(forName: "ByLabel")!
    precondition(template.entityName == "Shelf" && template.fetchLimit == 3 && template.predicate?.predicateFormat == "label == $LABEL")
    precondition(template.includesSubentities && template.returnsObjectsAsFaults)
    precondition(model.versionIdentifiers == ["1"] && model.localizationDictionary == ["Entity/Shelf": "Bookshelf"])
    precondition(model.entityVersionHashesByName == archivableModel().entityVersionHashesByName)
}

func testArchiving() {
    // Round trips, plain and secure.
    let model = archivableModel()
    let data = try! NSKeyedArchiver.archivedData(withRootObject: model, requiringSecureCoding: false)
    checkArchivedModel(unarchive(data, classes: ownClass) as! NSManagedObjectModel)
    let secure = try! NSKeyedArchiver.archivedData(withRootObject: model, requiringSecureCoding: true)
    let unarchiver = try! NSKeyedUnarchiver(forReadingFrom: secure)
    for name in archivedClassNames { unarchiver.setClass(ownClass(name), forClassName: name) }
    unarchiver.setClass(TaggedEntity.self, forClassName: "CDTTaggedEntity")
    checkArchivedModel(unarchiver.decodeObject(of: NSManagedObjectModel.self, forKey: NSKeyedArchiveRootObjectKey)!)

    // A model the model compiler wrote is an archive -initWithCoder: reads.
    let directory = scratchDirectory()
    let compiled = directory.appendingPathComponent("Library.mom")
    let momc = Process()
    momc.executableURL = URL(fileURLWithPath: "/usr/bin/xcrun")
    momc.arguments = ["momc", URL(fileURLWithPath: #filePath).deletingLastPathComponent().appendingPathComponent("Library.xcdatamodel").path, compiled.path]
    try! momc.run()
    momc.waitUntilExit()
    let fromCompiler = unarchive(try! Data(contentsOf: compiled), classes: ownClass) as! NSManagedObjectModel
    let volume = fromCompiler.entitiesByName["Volume"]!
    precondition(fromCompiler.entities.map(\.name) == ["Shelf", "Volume"])
    precondition(volume.attributesByName["name"]?.defaultValue as? String == "Untitled" && volume.attributesByName["name"]?.isOptional == false)
    precondition(volume.attributesByName["weight"]?.attributeType == .doubleAttributeType)
    precondition(volume.relationshipsByName["shelf"]?.inverseRelationship?.name == "volumes")
    precondition(fromCompiler.entitiesByName["Shelf"]!.relationshipsByName["volumes"]?.deleteRule == .cascadeDeleteRule)
    precondition(fromCompiler.entityVersionHashesByName == NSManagedObjectModel(contentsOf: compiled)!.entityVersionHashesByName)

    // The system framework reads this framework's archives, and this framework reads the system's.
    let ours = try! NSKeyedArchiver.archivedData(withRootObject: archivableModel(), requiringSecureCoding: false)
    // The test's subclasses are read as the system's base classes.
    let theirs = unarchive(ours, classes: { name in
        systemClass(["CDTTaggedEntity": "NSEntityDescription", "CDTUnitAttribute": "NSAttributeDescription"][name] ?? name)
    }, renamed: ["CDTTaggedEntity", "CDTUnitAttribute"]) as! NSObject
    precondition(object_getClass(theirs) === systemClass("NSManagedObjectModel"))
    let theirShelf = (theirs.value(forKey: "entitiesByName") as! [String: NSObject])["Shelf"]!
    precondition(theirShelf.value(forKey: "managedObjectClassName") as? String == "CDTShelf")
    let theirLabel = (theirShelf.value(forKey: "attributesByName") as! [String: NSObject])["label"]!
    precondition(theirLabel.value(forKey: "defaultValue") as? String == "Top" && theirLabel.value(forKey: "isOptional") as? Bool == false)
    let theirItems = (theirShelf.value(forKey: "relationshipsByName") as! [String: NSObject])["items"]!
    precondition(theirItems.value(forKey: "deleteRule") as? UInt == NSDeleteRule.cascadeDeleteRule.rawValue)
    precondition(theirItems.value(forKey: "isOrdered") as? Bool == true)

    let back = try! NSKeyedArchiver.archivedData(withRootObject: theirs, requiringSecureCoding: false)
    let fromSystem = unarchive(back, classes: ownClass) as! NSManagedObjectModel
    precondition(fromSystem.localizationDictionary == nil)
    let shelf = fromSystem.entitiesByName["Shelf"]!
    precondition(shelf.managedObjectClassName == "CDTShelf" && shelf.renamingIdentifier == "Rack")
    precondition(shelf.attributesByName["label"]?.defaultValue as? String == "Top")
    precondition(shelf.attributesByName["label"]?.renamingIdentifier == "title")
    precondition(shelf.relationshipsByName["items"]?.destinationEntity === shelf && shelf.relationshipsByName["items"]?.isOrdered == true)
    precondition(shelf.indexes.first?.elements.first?.property?.name == "label")
    precondition(Set(shelf.properties.map(\.name)) == ["label", "width", "items"])

    // A context keeps its settings, not its coordinator.
    let context = NSManagedObjectContext(concurrencyType: .privateQueueConcurrencyType)
    context.name = "archived"
    context.stalenessInterval = 5
    context.mergePolicy = NSMergePolicy(merge: .mergeByPropertyObjectTrumpMergePolicyType)
    context.persistentStoreCoordinator = NSPersistentStoreCoordinator(managedObjectModel: libraryModel())
    let contextData = try! NSKeyedArchiver.archivedData(withRootObject: context, requiringSecureCoding: false)
    let contextUnarchiver = try! NSKeyedUnarchiver(forReadingFrom: contextData)
    contextUnarchiver.requiresSecureCoding = false
    contextUnarchiver.setClass(ownClass("NSManagedObjectContext"), forClassName: "NSManagedObjectContext")
    let restored = contextUnarchiver.decodeObject(forKey: NSKeyedArchiveRootObjectKey) as! NSManagedObjectContext
    precondition(restored.name == nil && restored.stalenessInterval == 5 && restored.persistentStoreCoordinator == nil)
    precondition(restored.concurrencyType == .privateQueueConcurrencyType)
    precondition((restored.mergePolicy as! NSMergePolicy).mergeType == .mergeByPropertyObjectTrumpMergePolicyType)
}
