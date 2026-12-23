import Foundation
import ImageIOPrivate

private let metadataType = makeType("CGImageMetadata"), tagType = makeType("CGImageMetadataTag")

/// What a `CGImageMetadataRef` is, whether it can be changed or not.
final class ImageMetadata: NSObject {
    var tree: MetadataTree

    init(_ tree: MetadataTree) { self.tree = tree }
    @objc(_cfTypeID) func coreFoundationType() -> CFTypeID { metadataType }
    override var description: String { describe(self, "CGImageMetadata", " (\(tree.tags.count) tags)") }
}

/// What a `CGImageMetadataTagRef` is.
final class ImageMetadataTag: NSObject {
    let tag: MetadataTag

    init(_ tag: MetadataTag) { self.tag = tag }
    @objc(_cfTypeID) func coreFoundationType() -> CFTypeID { tagType }
    override var description: String { describe(self, "CGImageMetadataTag", " \(tag.prefix):\(tag.name) = \(tag.firstText ?? "")") }
}

private func metadata(_ object: AnyObject) -> ImageMetadata { unsafeDowncast(object, to: ImageMetadata.self) }
private func tag(_ object: AnyObject) -> MetadataTag { unsafeDowncast(object, to: ImageMetadataTag.self).tag }

/// A tag for a value of a program's: text, a number, other tags, or a list or dictionary of any of these.
private func makeTag(_ namespace: String, _ prefix: String, _ name: String, _ value: Any, _ kind: MetadataKind? = nil) -> MetadataTag? {
    if let given = value as? ImageMetadataTag {
        guard kind == nil || kind == given.tag.kind else { return nil }
        var tag = given.tag
        // A member of a list is named by its place; a field keeps its name.
        if name.hasPrefix("["), tag.language == nil { tag.name = name }
        return tag
    }
    if let list = value as? NSArray {
        let kind = kind ?? .orderedList
        guard kind != .text, kind != .structure else { return nil }
        let tag = MetadataTag(namespace: namespace, prefix: prefix, name: name, value: .list(list.map { PropertyValue($0) ?? .bytes([]) }), kind: kind)
        guard list.contains(where: { $0 is ImageMetadataTag || $0 is NSArray || $0 is NSDictionary }) else { return tag }
        var children: [MetadataTag] = []
        for (index, member) in list.enumerated() {
            guard let child = makeTag(namespace, prefix, "[\(index)]", member) else { return nil }
            children.append(child)
        }
        return MetadataTag(namespace: namespace, prefix: prefix, name: name, kind: kind, children: children)
    }
    if let table = value as? NSDictionary {
        guard kind == nil || kind == .structure else { return nil }
        var children: [MetadataTag] = []
        for key in table.allKeys.compactMap({ $0 as? String }).sorted() {
            guard let child = makeTag(namespace, prefix, key, table[key]!) else { return nil }
            children.append(child)
        }
        return MetadataTag(namespace: namespace, prefix: prefix, name: name, kind: .structure, children: children)
    }
    return PropertyValue(value).flatMap { MetadataTag(namespace: namespace, prefix: prefix, name: name, value: $0, kind: kind) }
}

// MARK: - Metadata

@_cdecl("CGImageMetadataGetTypeID")
public func metadataTypeID() -> CFTypeID { metadataType }

@_cdecl("CGImageMetadataCreateMutable")
public func createMetadata() -> Unmanaged<AnyObject>? { owned(ImageMetadata(MetadataTree())) }

@_cdecl("CGImageMetadataCreateMutableCopy")
public func copyMetadata(_ object: AnyObject) -> Unmanaged<AnyObject>? { owned(ImageMetadata(metadata(object).tree)) }

@_cdecl("CGImageMetadataCreateFromXMPData")
public func metadataFromPacket(_ data: NSData) -> Unmanaged<AnyObject>? { owned(XMPPacket.read([UInt8](data as Data)).map { ImageMetadata($0) }) }

@_cdecl("CGImageMetadataCreateXMPData")
public func packetFromMetadata(_ object: AnyObject, _ options: NSDictionary?) -> Unmanaged<AnyObject>? {
    owned(Data((XMPPacket.write(metadata(object).tree) ?? "").utf8) as NSData)
}

@_cdecl("CGImageMetadataCopyTags")
public func copyTags(_ object: AnyObject) -> Unmanaged<AnyObject>? {
    owned(metadata(object).tree.tags.map { ImageMetadataTag($0) } as NSArray)
}

@_cdecl("CGImageMetadataCopyTagWithPath")
public func copyTag(_ object: AnyObject, _ parent: AnyObject?, _ path: NSString) -> Unmanaged<AnyObject>? {
    owned(metadata(object).tree.tag(at: path as String, in: parent.map(tag)).map { ImageMetadataTag($0) })
}

@_cdecl("CGImageMetadataCopyStringValueWithPath")
public func copyText(_ object: AnyObject, _ parent: AnyObject?, _ path: NSString) -> Unmanaged<AnyObject>? {
    owned(metadata(object).tree.tag(at: path as String, in: parent.map(tag))?.firstText as NSString?)
}

@_cdecl("CGImageMetadataRegisterNamespaceForPrefix")
public func registerNamespace(_ object: AnyObject, _ namespace: NSString, _ prefix: NSString, _ error: UnsafeMutablePointer<Unmanaged<CFError>?>?) -> Bool {
    if metadata(object).tree.register(namespace: namespace as String, prefix: prefix as String) { return true }
    let known = metadata(object).tree.prefix(of: namespace as String) ?? ""
    let text = "Error: Cannot register the prefix '\(prefix)', '\(namespace)' is already associated with the prefix '\(known)'."
    error?.pointee = Unmanaged.passRetained(NSError(domain: "kCFErrorDomainCGImageMetadata", code: 4, userInfo: ["NSDescription": text]) as CFError)
    return false
}

@_cdecl("CGImageMetadataSetTagWithPath")
public func setTag(_ object: AnyObject, _ parent: AnyObject?, _ path: NSString, _ new: AnyObject) -> Bool {
    metadata(object).tree.set(tag(new), at: path as String, in: parent.map(tag))
}

@_cdecl("CGImageMetadataSetValueWithPath")
public func setValue(_ object: AnyObject, _ parent: AnyObject?, _ path: NSString, _ value: AnyObject) -> Bool {
    let own = parent.map(tag)
    // The path gives the tag its name; what is inside a value has the namespace in which it is put.
    let prefix = (path as String).split(separator: ":").first.map(String.init) ?? "", tree = metadata(object).tree
    guard let made = makeTag(own?.namespace ?? tree.namespaces[prefix] ?? "", own?.prefix ?? prefix, "", value) else { return false }
    return metadata(object).tree.set(made, at: path as String, in: own)
}

@_cdecl("CGImageMetadataRemoveTagWithPath")
public func removeTag(_ object: AnyObject, _ parent: AnyObject?, _ path: NSString) -> Bool {
    metadata(object).tree.remove(at: path as String, in: parent.map(tag))
}

@_cdecl("CGImageMetadataEnumerateTagsUsingBlock")
public func enumerateTags(_ object: AnyObject, _ root: NSString?, _ options: NSDictionary?, _ block: @convention(block) (NSString, AnyObject) -> Bool) {
    metadata(object).tree.enumerate(from: root as String?, recursively: options?.isOn("kCGImageMetadataEnumerateRecursively") ?? false) {
        block($0 as NSString, ImageMetadataTag($1))
    }
}

@_cdecl("CGImageMetadataCopyTagMatchingImageProperty")
public func tagOfProperty(_ object: AnyObject, _ dictionary: NSString, _ property: NSString) -> Unmanaged<AnyObject>? {
    guard let place = PropertyTags.path(for: property as String, in: dictionary as String) else { return nil }
    return owned(metadata(object).tree.tag(place.prefix, place.name).map { ImageMetadataTag($0) })
}

// QUIRK: the value is kept as it is, not in the form that a file would have for it. Observed on macOS 27.0; the public test pins it.
@_cdecl("CGImageMetadataSetValueMatchingImageProperty")
public func setValueOfProperty(_ object: AnyObject, _ dictionary: NSString, _ property: NSString, _ value: AnyObject) -> Bool {
    guard let place = PropertyTags.path(for: property as String, in: dictionary as String),
          let made = makeTag(MetadataTree.knownNamespaces[place.prefix]!, place.prefix, place.name, value) else { return false }
    metadata(object).tree.put(made)
    return true
}

// MARK: - Tags

@_cdecl("CGImageMetadataTagGetTypeID")
public func tagTypeID() -> CFTypeID { tagType }

@_cdecl("CGImageMetadataTagCreate")
public func createTag(_ namespace: NSString?, _ prefix: NSString?, _ name: NSString?, _ type: Int32, _ value: AnyObject?) -> Unmanaged<AnyObject>? {
    guard let namespace = namespace as String?, let name = name as String?, let value, type == 0 || MetadataKind(rawValue: type) != nil,
          let prefix = prefix as String? ?? MetadataTree().prefix(of: namespace) else { return nil }
    return owned(makeTag(namespace, prefix, name, value, MetadataKind(rawValue: type)).map { ImageMetadataTag($0) })
}

@_cdecl("CGImageMetadataTagCopyNamespace")
public func namespaceOfTag(_ object: AnyObject) -> Unmanaged<AnyObject>? { owned(tag(object).namespace as NSString) }

@_cdecl("CGImageMetadataTagCopyPrefix")
public func prefixOfTag(_ object: AnyObject) -> Unmanaged<AnyObject>? { owned(tag(object).prefix as NSString) }

@_cdecl("CGImageMetadataTagCopyName")
public func nameOfTag(_ object: AnyObject) -> Unmanaged<AnyObject>? { owned(tag(object).name as NSString) }

@_cdecl("CGImageMetadataTagGetType")
public func typeOfTag(_ object: AnyObject) -> Int32 { tag(object).kind.rawValue }

@_cdecl("CGImageMetadataTagCopyValue")
public func valueOfTag(_ object: AnyObject) -> Unmanaged<AnyObject>? {
    let tag = tag(object)
    switch tag.kind {
    case .text: return owned(tag.text as NSString)
    case .structure: return owned(Dictionary(tag.children.map { ($0.name, ImageMetadataTag($0)) }) { $1 } as NSDictionary)
    default: return owned(tag.children.map { ImageMetadataTag($0) } as NSArray)
    }
}

@_cdecl("CGImageMetadataTagCopyQualifiers")
public func qualifiersOfTag(_ object: AnyObject) -> Unmanaged<AnyObject>? {
    let qualifiers = tag(object).qualifiers
    return qualifiers.isEmpty ? nil : owned(qualifiers.map { ImageMetadataTag($0) } as NSArray)
}
