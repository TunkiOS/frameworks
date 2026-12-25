import Foundation
import MetadataPrivate

// The C functions for the schema and for labels. The schema is the table of the private module. There are no
// labels.

/// The names of every attribute the schema has, in a new array.
@_cdecl("MDSchemaCopyAllAttributes")
public func copyAllAttributes() -> Unmanaged<NSArray>? {
    .passRetained(Schema.names as NSArray)
}

/// What the schema says of an attribute, in a new dictionary: its name, the Core Foundation type of its values
/// and whether it has several. Nothing for a name the schema does not have.
@_cdecl("MDSchemaCopyMetaAttributesForAttribute")
public func copyMetaAttributes(_ name: NSString?) -> Unmanaged<NSDictionary>? {
    guard let name, let info = Schema.info(for: name as String) else { return nil }
    let type: CFTypeID = switch info.kind {
    case .string: CFStringGetTypeID()
    case .number: CFNumberGetTypeID()
    case .date: CFDateGetTypeID()
    case .flag: CFBooleanGetTypeID()
    }
    let result: NSDictionary = [
        "kMDAttributeName": info.name,
        "kMDAttributeType": NSNumber(value: type),
        "kMDAttributeMultiValued": NSNumber(value: info.isMultiValued),
    ]
    return .passRetained(result)
}

/// A name to show for an attribute, retained: its own name in words. Nothing for a name the schema lacks.
@_cdecl("MDSchemaCopyDisplayNameForAttribute")
public func copyDisplayName(_ name: NSString?) -> Unmanaged<NSString>? {
    guard let name else { return nil }
    return Schema.displayName(for: name as String).map { .passRetained($0 as NSString) }
}

/// A sentence about an attribute. None is written here.
@_cdecl("MDSchemaCopyDisplayDescriptionForAttribute")
public func copyDisplayDescription(_ name: NSString?) -> Unmanaged<NSString>? { nil }

/// The attributes that matter for a type of content, in a new dictionary of lists: all empty here, for a type
/// that is declared. Nothing for a type that is not.
@_cdecl("MDSchemaCopyAttributesForContentType")
public func copyAttributes(forContentType type: NSString?) -> Unmanaged<NSDictionary>? {
    guard let type, ContentTypes.isDeclared(type as String) else { return nil }
    let result: NSDictionary = [
        "kMDAttributeDisplayValues": NSArray(), "kMDAttributeReadOnlyValues": NSArray(), "kMDAttributeAllValues": NSArray(),
        "kMDExporterAvaliable": NSNumber(value: false),
    ]
    return .passRetained(result)
}

// MARK: Labels

/// The Core Foundation type of a label. No label is ever made.
@_cdecl("MDLabelGetTypeID")
public func labelTypeID() -> CFTypeID { ObjectType.label }

/// The kinds of label there are, in a new array: none.
@_cdecl("MDCopyLabelKinds")
public func copyLabelKinds() -> Unmanaged<NSArray>? { .passRetained(NSArray()) }

/// The labels of an item, in a new array: none.
@_cdecl("MDItemCopyLabels")
public func copyLabels(_ reference: AnyObject?) -> Unmanaged<NSArray>? {
    reference is Item ? .passRetained(NSArray()) : nil
}

/// The labels of a kind, in a new array: none.
@_cdecl("MDCopyLabelsWithKind")
public func copyLabels(withKind kind: NSString?) -> Unmanaged<NSArray>? { .passRetained(NSArray()) }

/// The labels an expression chooses, in a new array: none.
@_cdecl("MDCopyLabelsMatchingExpression")
public func copyLabels(matching expression: NSString?) -> Unmanaged<NSArray>? { .passRetained(NSArray()) }

/// The label with an identifier. There is none.
@_cdecl("MDCopyLabelWithUUID")
public func copyLabel(withUUID identifier: CFUUID?) -> Unmanaged<AnyObject>? { nil }

/// Makes a label. Labels can't be made here, so the answer is nothing.
@_cdecl("MDLabelCreate")
public func createLabel(_ allocator: CFAllocator?, _ name: NSString?, _ kind: NSString?, _ domain: UInt32) -> Unmanaged<AnyObject>? { nil }

/// An attribute of a label. With no labels, nothing.
@_cdecl("MDLabelCopyAttribute")
public func copyLabelAttribute(_ label: AnyObject?, _ name: NSString?) -> Unmanaged<AnyObject>? { nil }

/// The name of the attribute a label sets on items. With no labels, nothing.
@_cdecl("MDLabelCopyAttributeName")
public func copyLabelAttributeName(_ label: AnyObject?) -> Unmanaged<NSString>? { nil }

/// Changes a label's attributes. With no labels, it fails.
@_cdecl("MDLabelSetAttributes")
public func setLabelAttributes(_ label: AnyObject?, _ attributes: NSDictionary?) -> UInt8 { 0 }

/// Deletes a label. With no labels, it fails.
@_cdecl("MDLabelDelete")
public func deleteLabel(_ label: AnyObject?) -> UInt8 { 0 }

/// Puts a label on an item. With no labels, it fails.
@_cdecl("MDItemSetLabel")
public func setLabel(_ item: AnyObject?, _ label: AnyObject?) -> UInt8 { 0 }

/// Takes a label off an item. With no labels, it fails.
@_cdecl("MDItemRemoveLabel")
public func removeLabel(_ item: AnyObject?, _ label: AnyObject?) -> UInt8 { 0 }
