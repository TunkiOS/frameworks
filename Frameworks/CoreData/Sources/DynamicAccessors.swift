import Foundation
import ObjectiveC

/// The accessors of managed object subclasses' dynamic properties (`@dynamic` in Objective-C,
/// `@NSManaged` in Swift), added to the class the first time one is called.
///
/// A getter or setter is added for a property the class declares, typed by the property's
/// declared type. For each to-many relationship of the class's entity, the mutators key-value
/// coding names (`add<Key>Object:`, `remove<Key>Object:`, `add<Key>:`, `remove<Key>:`) are added too.
enum DynamicAccessors {
    /// Adds the method for a selector if it is a dynamic accessor; whether one was added.
    static func resolve(_ selector: Selector, in cls: AnyClass) -> Bool {
        guard cls !== NSManagedObject.self else { return false }
        let name = NSStringFromSelector(selector)
        if let (property, kind) = declaredProperty(for: name, in: cls) {
            return add(property: property, kind: kind, selector: selector, to: cls)
        }
        return addMutator(named: name, selector: selector, to: cls)
    }

    private enum Kind { case getter, setter }

    /// The declared property a selector reads or writes, if any.
    private static func declaredProperty(for selectorName: String, in cls: AnyClass) -> (objc_property_t, Kind)? {
        var current: AnyClass? = cls
        while let candidate = current, candidate !== NSManagedObject.self {
            var count: UInt32 = 0
            if let list = class_copyPropertyList(candidate, &count) {
                defer { free(list) }
                for index in 0..<Int(count) {
                    let property = list[index]
                    let name = String(cString: property_getName(property))
                    let getter = attribute("G", of: property) ?? name
                    let setter = attribute("S", of: property) ?? "set" + name.prefix(1).uppercased() + name.dropFirst() + ":"
                    if selectorName == getter { return (property, .getter) }
                    if selectorName == setter, attribute("R", of: property) == nil { return (property, .setter) }
                }
            }
            current = class_getSuperclass(candidate)
        }
        return nil
    }

    private static func attribute(_ code: String, of property: objc_property_t) -> String? {
        guard let value = property_copyAttributeValue(property, code) else { return nil }
        defer { free(value) }
        return String(cString: value)
    }

    /// Adds a typed getter or setter for a declared property.
    private static func add(property: objc_property_t, kind: Kind, selector: Selector, to cls: AnyClass) -> Bool {
        let key = String(cString: property_getName(property))
        guard let encoding = attribute("T", of: property), let code = encoding.first else { return false }
        let imp: IMP?
        let types: String
        switch kind {
        case .getter:
            imp = getter(key, code)
            types = String(code) + "@:"
        case .setter:
            imp = setter(key, code)
            types = "v@:" + String(code)
        }
        guard let imp else { return false }
        return class_addMethod(cls, selector, imp, types)
    }

    private static func number(_ object: NSManagedObject, _ key: String) -> NSNumber? {
        object.accessValue(forKey: key) as? NSNumber
    }

    private static func getter(_ key: String, _ code: Character) -> IMP? {
        let block: Any
        switch code {
        case "@", "#":
            let get: @convention(block) (NSManagedObject) -> AnyObject? = { $0.accessValue(forKey: key).map { $0 as AnyObject } }
            block = get
        case "c":
            let get: @convention(block) (NSManagedObject) -> Int8 = { number($0, key)?.int8Value ?? 0 }
            block = get
        case "C":
            let get: @convention(block) (NSManagedObject) -> UInt8 = { number($0, key)?.uint8Value ?? 0 }
            block = get
        case "s":
            let get: @convention(block) (NSManagedObject) -> Int16 = { number($0, key)?.int16Value ?? 0 }
            block = get
        case "S":
            let get: @convention(block) (NSManagedObject) -> UInt16 = { number($0, key)?.uint16Value ?? 0 }
            block = get
        case "i":
            let get: @convention(block) (NSManagedObject) -> Int32 = { number($0, key)?.int32Value ?? 0 }
            block = get
        case "I":
            let get: @convention(block) (NSManagedObject) -> UInt32 = { number($0, key)?.uint32Value ?? 0 }
            block = get
        case "l", "q":
            let get: @convention(block) (NSManagedObject) -> Int64 = { number($0, key)?.int64Value ?? 0 }
            block = get
        case "L", "Q":
            let get: @convention(block) (NSManagedObject) -> UInt64 = { number($0, key)?.uint64Value ?? 0 }
            block = get
        case "f":
            let get: @convention(block) (NSManagedObject) -> Float = { number($0, key)?.floatValue ?? 0 }
            block = get
        case "d":
            let get: @convention(block) (NSManagedObject) -> Double = { number($0, key)?.doubleValue ?? 0 }
            block = get
        case "B":
            let get: @convention(block) (NSManagedObject) -> Bool = { number($0, key)?.boolValue ?? false }
            block = get
        default:
            return nil
        }
        return imp_implementationWithBlock(block)
    }

    private static func setter(_ key: String, _ code: Character) -> IMP? {
        let block: Any
        switch code {
        case "@", "#":
            let set: @convention(block) (NSManagedObject, AnyObject?) -> Void = { $0.changeValue($1, forKey: key) }
            block = set
        case "c":
            let set: @convention(block) (NSManagedObject, Int8) -> Void = { $0.changeValue(NSNumber(value: $1), forKey: key) }
            block = set
        case "C":
            let set: @convention(block) (NSManagedObject, UInt8) -> Void = { $0.changeValue(NSNumber(value: $1), forKey: key) }
            block = set
        case "s":
            let set: @convention(block) (NSManagedObject, Int16) -> Void = { $0.changeValue(NSNumber(value: $1), forKey: key) }
            block = set
        case "S":
            let set: @convention(block) (NSManagedObject, UInt16) -> Void = { $0.changeValue(NSNumber(value: $1), forKey: key) }
            block = set
        case "i":
            let set: @convention(block) (NSManagedObject, Int32) -> Void = { $0.changeValue(NSNumber(value: $1), forKey: key) }
            block = set
        case "I":
            let set: @convention(block) (NSManagedObject, UInt32) -> Void = { $0.changeValue(NSNumber(value: $1), forKey: key) }
            block = set
        case "l", "q":
            let set: @convention(block) (NSManagedObject, Int64) -> Void = { $0.changeValue(NSNumber(value: $1), forKey: key) }
            block = set
        case "L", "Q":
            let set: @convention(block) (NSManagedObject, UInt64) -> Void = { $0.changeValue(NSNumber(value: $1), forKey: key) }
            block = set
        case "f":
            let set: @convention(block) (NSManagedObject, Float) -> Void = { $0.changeValue(NSNumber(value: $1), forKey: key) }
            block = set
        case "d":
            let set: @convention(block) (NSManagedObject, Double) -> Void = { $0.changeValue(NSNumber(value: $1), forKey: key) }
            block = set
        case "B":
            let set: @convention(block) (NSManagedObject, Bool) -> Void = { $0.changeValue(NSNumber(value: $1), forKey: key) }
            block = set
        default:
            return nil
        }
        return imp_implementationWithBlock(block)
    }

    /// Adds a to-many mutator of the class's entity, if the selector names one.
    private static func addMutator(named name: String, selector: Selector, to cls: AnyClass) -> Bool {
        var entityClass: AnyClass? = cls
        var entity: NSEntityDescription?
        while let candidate = entityClass, candidate !== NSManagedObject.self, entity == nil {
            entity = EntityClasses.entity(for: candidate)
            entityClass = class_getSuperclass(candidate)
        }
        guard let entity else { return false }
        let forms: [(prefix: String, suffix: String, adding: Bool, single: Bool)] = [
            ("add", "Object:", true, true), ("remove", "Object:", false, true),
            ("add", ":", true, false), ("remove", ":", false, false),
        ]
        for form in forms where name.hasPrefix(form.prefix) && name.hasSuffix(form.suffix) {
            let capitalized = name.dropFirst(form.prefix.count).dropLast(form.suffix.count)
            guard let first = capitalized.first else { continue }
            let key = first.lowercased() + capitalized.dropFirst()
            guard let relationship = entity.relationship(named: key), relationship.isToMany else { continue }
            let block: Any
            if form.single {
                let mutate: @convention(block) (NSManagedObject, NSManagedObject) -> Void = form.adding
                    ? { $0.changeRelated(key, adding: [$1]) } : { $0.changeRelated(key, removing: [$1]) }
                block = mutate
            } else {
                let mutate: @convention(block) (NSManagedObject, AnyObject) -> Void = form.adding
                    ? { $0.changeRelated(key, adding: DescribedValues.objects(in: $1)) }
                    : { $0.changeRelated(key, removing: DescribedValues.objects(in: $1)) }
                block = mutate
            }
            return class_addMethod(cls, selector, imp_implementationWithBlock(block), "v@:@")
        }
        return false
    }
}
