internal import CoreTextPrivate
import Foundation

// Fonts, their descriptors and collections are toll-free bridged: a CTFontRef is an NSFont or a UIFont too, and the
// other way round. The classes programs know are those of the frameworks above this one, which it can't depend on. So it
// looks for a class of theirs when it hands out an object, and asks it for one that holds its own. What it is given back, it asks for
// what is held. Without those frameworks, or with ones that don't answer this, programs get Core Text's own objects.

/// How one kind of object crosses into the frameworks above and back.
struct Bridge: @unchecked Sendable {
    /// The classes that make objects for Core Text, of UIKit and of AppKit; a Mac Catalyst program has both kits, and
    /// UIKit's fonts. They have names of their own, as the system may have loaded another NSFont.
    private static let makers = ["UIKitFontBridge", "AppKitFontBridge"]
    /// The class method that makes an object which holds one of Core Text's.
    let make: Selector
    /// The method that gives the object of Core Text's back.
    let held: Selector

    static let font = Bridge(make: Selector(("fontWithCoreTextFont:")), held: Selector(("_coreTextFont")))
    static let descriptor = Bridge(make: Selector(("fontDescriptorWithCoreTextFontDescriptor:")), held: Selector(("_coreTextFontDescriptor")))
    /// A collection may change in either framework, so what crosses is what it says, not an object to share.
    static let collection = Bridge(make: Selector(("fontCollectionWithCoreTextState:")), held: Selector(("_coreTextState")))

    /// The class that makes such objects; nil where no framework above has one, which one that is loaded later may.
    var maker: AnyClass? {
        for name in Bridge.makers {
            if let type: AnyClass = objc_lookUpClass(name), class_getClassMethod(type, make) != nil { return type }
        }
        return nil
    }

    /// An object of the framework above for one of Core Text's; nil where no framework has one.
    func wrap(_ object: AnyObject) -> AnyObject? { maker.flatMap { wrap(object, by: $0) } }

    private func wrap(_ object: AnyObject, by maker: AnyClass) -> AnyObject? { (maker as AnyObject).perform(make, with: object)?.takeUnretainedValue() }

    /// Such objects for some of Core Text's; those themselves where no framework has them.
    func wrap(all objects: [AnyObject]) -> NSArray {
        guard let maker else { return objects as NSArray }
        return objects.map { wrap($0, by: maker) ?? $0 } as NSArray
    }

    /// What an object of a framework above holds, if it is one that does.
    func unwrap(_ object: AnyObject) -> AnyObject? {
        object.responds(to: held) ? object.perform(held)?.takeUnretainedValue() : nil
    }
}

/// The object as programs are to have it.
func bridged(_ object: AnyObject) -> AnyObject {
    if object is NativeFont { return Bridge.font.wrap(object) ?? object }
    if object is NativeFontDescriptor { return Bridge.descriptor.wrap(object) ?? object }
    if let collection = object as? NativeFontCollection { return Bridge.collection.wrap(collection.state) ?? object }
    return object
}

/// The descriptors as programs are to have them.
func bridged(_ descriptors: [NativeFontDescriptor]) -> NSArray { Bridge.descriptor.wrap(all: descriptors) }

extension NativeFontCollection {
    /// The keys of what a collection says.
    private enum Key { static let queries = "queries", exclusions = "exclusions", options = "options" }

    /// The descriptor of nothing, which asks for every font.
    private static let everything = NativeFontDescriptor([:])

    /// What the collection says, for a collection of another framework to be made of.
    var state: NSDictionary {
        var state: [String: Any] = [Key.queries: bridged(queries ?? [NativeFontCollection.everything]), Key.options: options]
        if let exclusions { state[Key.exclusions] = bridged(exclusions) }
        return state as NSDictionary
    }

    /// The collection an object is, or one that says the same as another framework's does.
    static func of(_ object: AnyObject) -> NativeFontCollection? {
        if let collection = object as? NativeFontCollection { return collection }
        guard let state = Bridge.collection.unwrap(object) as? NSDictionary else { return nil }
        func descriptors(_ key: String) -> [NativeFontDescriptor]? { (state[key] as? NSArray)?.compactMap { NativeFontDescriptor.of($0) } }
        let queries = descriptors(Key.queries) ?? []
        let collection = NativeFontCollection(queries == [everything] ? nil : queries, options: state[Key.options] as? NSDictionary)
        collection.exclusions = descriptors(Key.exclusions)
        return collection
    }

    /// Changes descriptors of the collection a reference is to, in the object the program has.
    static func change(_ reference: OpaquePointer?, _ property: ReferenceWritableKeyPath<NativeFontCollection, [NativeFontDescriptor]?>, named name: String,
                       to descriptors: [NativeFontDescriptor]?) {
        guard let object: NSObject = object(reference) else { return }
        if let collection = object as? NativeFontCollection {
            collection[keyPath: property] = descriptors
        } else if object.responds(to: Selector("set\(name.prefix(1).uppercased())\(name.dropFirst()):")) {
            object.setValue(descriptors.map { bridged($0) }, forKey: name)
        }
    }
}
