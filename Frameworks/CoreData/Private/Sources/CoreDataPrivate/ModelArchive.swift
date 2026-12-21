#if canImport(FoundationEssentials)
import FoundationEssentials
#else
import Foundation
#endif
import CoreModel

// Compiled models. The model compiler writes a .mom file as a keyed archive
// of the model's descriptions, each encoded under the keys ArchiveKey lists
// (ArchiveLayout.swift): the model's entities by name; each entity's name,
// class name, abstract flag, superentity and properties by name; each
// property's name
// and optional and transient flags, plus an attribute's type and default
// value, or a relationship's destination, inverse, delete rule and counts.
// A flag or count that is false or zero is left out. A .momd directory holds
// a model's versions, VersionInfo.plist naming the current one.

/// Why a compiled model could not be read.
public enum ModelFileError: Error, Equatable, Sendable {
    /// The path names neither a .mom file nor a .momd directory with one.
    case notModel(String)
    /// The file holds no model.
    case noModel
}

extension ManagedModel {
    /// Reads a model from a compiled model's bytes.
    public init(archive bytes: [UInt8]) throws {
        let archive = try KeyedArchive(bytes: bytes)
        let model = archive.topObject(forKey: "root").flatMap { $0.className == "NSManagedObjectModel" ? $0 : nil }
            ?? archive.objects(ofClass: "NSManagedObjectModel").first
        guard let model else { throw ModelFileError.noModel }
        let entities = model.object(forKey: ArchiveKey.entities.rawValue)?.entries.compactMap { entry -> ModelEntity? in
            guard case .uid(let index) = entry.value, let object = archive.object(at: index) else { return nil }
            return ModelArchiveReader.entity(object)
        } ?? []
        self.init(entities: entities)
    }

    /// Reads a model from a .mom file, or the current version in a .momd directory.
    public init(contentsOf url: URL) throws {
        guard let file = ModelFiles.compiledModel(at: url.path) else { throw ModelFileError.notModel(url.path) }
        let data = try Data(contentsOf: URL(fileURLWithPath: file))
        try self.init(archive: [UInt8](data))
    }

    /// Every model in a directory of resources merged into one, models read
    /// in name order; a file that is no model is skipped.
    public static func merged(inDirectory directory: URL) -> ManagedModel {
        ModelFiles.models(inDirectory: directory.path).reduce(ManagedModel()) { merged, file in
            guard let model = try? ManagedModel(contentsOf: URL(fileURLWithPath: file)) else { return merged }
            return merged.merged(with: model)
        }
    }
}

/// Finding compiled models on disk.
public enum ModelFiles {
    /// The .mom file a path names: itself, or the current version of a .momd
    /// directory, which its VersionInfo.plist names; with no such file, the
    /// version named as the directory is, else the last by name.
    public static func compiledModel(at path: String) -> String? {
        let trimmed = path.hasSuffix("/") ? String(path.dropLast()) : path
        guard trimmed.hasSuffix(".momd") else { return trimmed.hasSuffix(".mom") ? trimmed : nil }
        let names = ((try? FileManager.default.contentsOfDirectory(atPath: trimmed)) ?? []).filter { $0.hasSuffix(".mom") }
        if let current = currentVersion(inDirectory: trimmed), names.contains(current + ".mom") {
            return trimmed + "/" + current + ".mom"
        }
        let base = String(String(trimmed.split(separator: "/").last ?? "").dropLast(".momd".count)) + ".mom"
        if names.contains(base) { return trimmed + "/" + base }
        return names.sorted().last.map { trimmed + "/" + $0 }
    }

    /// The model files among a directory's entries, in name order: each .mom,
    /// and each .momd's current version.
    public static func models(inDirectory path: String) -> [String] {
        let names = (try? FileManager.default.contentsOfDirectory(atPath: path)) ?? []
        return names.sorted().compactMap { name in
            if name.hasSuffix(".momd") { return compiledModel(at: path + "/" + name) }
            return name.hasSuffix(".mom") ? path + "/" + name : nil
        }
    }

    /// Every model file among a directory's entries, in name order: each .mom, and every version
    /// in each .momd.
    public static func allVersions(inDirectory path: String) -> [String] {
        let names = (try? FileManager.default.contentsOfDirectory(atPath: path)) ?? []
        return names.sorted().flatMap { name -> [String] in
            if name.hasSuffix(".momd") {
                let versions = (try? FileManager.default.contentsOfDirectory(atPath: path + "/" + name)) ?? []
                return versions.filter { $0.hasSuffix(".mom") }.sorted().map { path + "/" + name + "/" + $0 }
            }
            return name.hasSuffix(".mom") ? [path + "/" + name] : []
        }
    }

    private struct VersionInfo: Decodable {
        var current: String?
        enum CodingKeys: String, CodingKey { case current = "NSManagedObjectModel_CurrentVersionName" }
    }

    /// The current version VersionInfo.plist names, in XML or binary form.
    static func currentVersion(inDirectory path: String) -> String? {
        guard let data = try? Data(contentsOf: URL(fileURLWithPath: path + "/VersionInfo.plist")) else { return nil }
        if let info = try? PropertyListDecoder().decode(VersionInfo.self, from: data) { return info.current }
        return (try? BinaryPropertyListReader(data: data).read())?["NSManagedObjectModel_CurrentVersionName"]?.stringValue
    }
}

/// Reads the descriptions in a model archive.
enum ModelArchiveReader {
    static func entity(_ object: KeyedObject) -> ModelEntity? {
        guard let name = object.string(forKey: ArchiveKey.entityName.rawValue) else { return nil }
        var properties: [ModelProperty] = []
        for entry in object.object(forKey: ArchiveKey.properties.rawValue)?.entries ?? [] {
            guard case .uid(let index) = entry.value, let property = object.archive.object(at: index),
                  let described = self.property(property) else { continue }
            properties.append(described)
        }
        return ModelEntity(
            name: name,
            className: object.string(forKey: ArchiveKey.className.rawValue) ?? "NSManagedObject",
            isAbstract: object.bool(forKey: ArchiveKey.isAbstract.rawValue),
            superentityName: object.object(forKey: ArchiveKey.superentity.rawValue)?.string(forKey: ArchiveKey.entityName.rawValue),
            properties: properties)
    }

    static func property(_ object: KeyedObject) -> ModelProperty? {
        guard let name = object.string(forKey: ArchiveKey.propertyName.rawValue) else { return nil }
        let optional = object.bool(forKey: ArchiveKey.isOptional.rawValue)
        let transient = object.bool(forKey: ArchiveKey.isTransient.rawValue)
        let classes = object.classHierarchy
        if classes.contains("NSRelationshipDescription") {
            let destination = object.object(forKey: ArchiveKey.destinationEntity.rawValue)?.string(forKey: ArchiveKey.entityName.rawValue)
                ?? object.string(forKey: ArchiveKey.destinationEntityName.rawValue) ?? ""
            let inverse = object.object(forKey: ArchiveKey.inverseRelationship.rawValue)?.string(forKey: ArchiveKey.propertyName.rawValue)
                ?? object.string(forKey: ArchiveKey.inverseRelationshipName.rawValue)
            return .relationship(ModelRelationship(
                name: name, destinationEntity: destination, inverseName: inverse,
                minCount: Int(object.integer(forKey: ArchiveKey.minCount.rawValue)), maxCount: Int(object.integer(forKey: ArchiveKey.maxCount.rawValue)),
                deleteRule: ArchiveLayout.deleteRule(code: object.integer(forKey: ArchiveKey.deleteRule.rawValue)),
                isOptional: optional, isTransient: transient))
        }
        guard classes.contains("NSAttributeDescription") else { return nil }
        let kind = AttributeKind(code: UInt(clamping: object.integer(forKey: ArchiveKey.attributeType.rawValue)))
        return .attribute(ModelAttribute(
            name: name, kind: kind, isOptional: optional, isTransient: transient,
            defaultValue: defaultValue(object, kind: kind),
            valueClassName: object.string(forKey: ArchiveKey.attributeValueClassName.rawValue),
            valueTransformerName: object.string(forKey: ArchiveKey.valueTransformerName.rawValue)))
    }

    /// An attribute's default value, from the archived number, string, date,
    /// data, UUID or URL object.
    static func defaultValue(_ object: KeyedObject, kind: AttributeKind) -> AttributeValue {
        guard let raw = object[ArchiveKey.defaultValue.rawValue] else { return .null }
        let value: AttributeValue
        if case .uid(let index) = raw, let archived = object.archive.object(at: index), case .dictionary = archived.value {
            value = archivedValue(archived)
        } else {
            switch object.archive.resolve(raw) {
            case .integer(let number)?: value = .int64(number)
            case .real(let number)?: value = .double(number)
            case .bool(let flag)?: value = .bool(flag)
            case .string(let text)?: value = .string(text)
            case .date(let seconds)?: value = .date(Date(timeIntervalSinceReferenceDate: seconds))
            case .data(let bytes)?: value = .data(Data(bytes))
            default: value = .null
            }
        }
        return kind.coerce(value)
    }

    private static func archivedValue(_ object: KeyedObject) -> AttributeValue {
        let classes = object.classHierarchy
        if classes.contains("NSDate"), let seconds = object.resolved("NS.time") {
            switch seconds {
            case .real(let value): return .date(Date(timeIntervalSinceReferenceDate: value))
            case .integer(let value): return .date(Date(timeIntervalSinceReferenceDate: Double(value)))
            default: return .null
            }
        }
        if classes.contains("NSUUID"), case .data(let bytes)? = object.resolved("NS.uuidbytes"), bytes.count == 16 {
            let tuple = (bytes[0], bytes[1], bytes[2], bytes[3], bytes[4], bytes[5], bytes[6], bytes[7],
                         bytes[8], bytes[9], bytes[10], bytes[11], bytes[12], bytes[13], bytes[14], bytes[15])
            return .uuid(UUID(uuid: tuple))
        }
        if classes.contains("NSURL"), let relative = object.object(forKey: "NS.relative")?.stringValue ?? object.string(forKey: "NS.relative") {
            return URL(string: relative).map(AttributeValue.url) ?? .null
        }
        if classes.contains("NSData"), case .data(let bytes)? = object.resolved("NS.data") ?? object.resolved("NS.bytes") {
            return .data(Data(bytes))
        }
        if let text = object.stringValue { return .string(text) }
        return .null
    }
}
