#if canImport(FoundationEssentials)
import FoundationEssentials
#else
import Foundation
#endif
import CoreModel
@testable import CoreDataPrivate

// A model exercising every relationship shape and delete rule, and helpers
// for writing binary property lists and keyed archives in tests.

enum Fixtures {
    /// Departments employ people (deny), people own pets (cascade), belong to
    /// a department (nullify), share tags (many-to-many, nullify), drive a car
    /// (no inverse, no action); employees are people with a salary; animals
    /// are an abstract entity of pets.
    static let model = ManagedModel(entities: [
        ModelEntity(name: "Department", properties: [
            .attribute(ModelAttribute(name: "name", kind: .string, isOptional: false)),
            .relationship(ModelRelationship(name: "people", destinationEntity: "Person", inverseName: "department",
                                            maxCount: 0, deleteRule: .deny)),
        ]),
        ModelEntity(name: "Person", properties: [
            .attribute(ModelAttribute(name: "name", kind: .string, isOptional: false)),
            .attribute(ModelAttribute(name: "age", kind: .integer16, defaultValue: .int64(7))),
            .attribute(ModelAttribute(name: "id", kind: .uuid)),
            .attribute(ModelAttribute(name: "scratch", kind: .string, isTransient: true)),
            .attribute(ModelAttribute(name: "anything", kind: .undefined, isTransient: true)),
            .relationship(ModelRelationship(name: "pets", destinationEntity: "Pet", inverseName: "owner",
                                            maxCount: 0, deleteRule: .cascade)),
            .relationship(ModelRelationship(name: "department", destinationEntity: "Department", inverseName: "people",
                                            deleteRule: .nullify)),
            .relationship(ModelRelationship(name: "tags", destinationEntity: "Tag", inverseName: "people",
                                            maxCount: 0, deleteRule: .nullify)),
            .relationship(ModelRelationship(name: "car", destinationEntity: "Car", deleteRule: .noAction)),
        ]),
        ModelEntity(name: "Employee", superentityName: "Person", properties: [
            .attribute(ModelAttribute(name: "salary", kind: .double, defaultValue: .double(0))),
        ]),
        ModelEntity(name: "Animal", isAbstract: true, properties: [
            .attribute(ModelAttribute(name: "name", kind: .string)),
        ]),
        ModelEntity(name: "Pet", superentityName: "Animal", properties: [
            .relationship(ModelRelationship(name: "owner", destinationEntity: "Person", inverseName: "pets",
                                            deleteRule: .nullify)),
        ]),
        ModelEntity(name: "Tag", properties: [
            .attribute(ModelAttribute(name: "label", kind: .string)),
            .relationship(ModelRelationship(name: "people", destinationEntity: "Person", inverseName: "tags",
                                            maxCount: 0, deleteRule: .nullify)),
        ]),
        ModelEntity(name: "Car", properties: [
            .attribute(ModelAttribute(name: "make", kind: .string)),
        ]),
    ])

    static func coordinator(_ type: StoreType = .inMemory, url: URL? = nil) throws -> StoreCoordinator {
        let coordinator = StoreCoordinator(model: model)
        try coordinator.addStore(type: type, url: url)
        return coordinator
    }

    static func context(_ type: StoreType = .inMemory) throws -> ObjectContext {
        ObjectContext(coordinator: try coordinator(type))
    }

    @discardableResult
    static func person(_ context: ObjectContext, _ name: String, age: Int = 30) throws -> ManagedObject {
        let person = try context.insert(entityNamed: "Person")
        try person.setAttribute(.string(name), forKey: "name")
        try person.setAttribute(.int64(Int64(age)), forKey: "age")
        return person
    }

    static func name(_ object: ManagedObject) -> String? {
        if case .string(let text)? = try? object.attribute("name") { return text }
        return nil
    }

    static func names(_ objects: [ManagedObject]) -> [String] {
        objects.compactMap(name)
    }

    static func temporaryDirectory() throws -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("CoreDataPrivateTests-" + UUID().uuidString)
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }
}

/// Writes binary property lists: every value its own object, references two bytes wide.
enum PropertyListWriter {
    static func write(_ root: PropertyListValue) -> [UInt8] {
        var objects: [[UInt8]] = []
        func add(_ value: PropertyListValue) -> Int {
            let index = objects.count
            objects.append([])
            objects[index] = encode(value, add)
            return index
        }
        _ = add(root)
        var bytes = Array("bplist00".utf8)
        var offsets: [Int] = []
        for object in objects {
            offsets.append(bytes.count)
            bytes += object
        }
        let tableStart = bytes.count
        for offset in offsets { bytes += bigEndian(UInt64(offset), width: 4) }
        bytes += [0, 0, 0, 0, 0, 0, 4, 2]
        bytes += bigEndian(UInt64(objects.count), width: 8)
        bytes += bigEndian(0, width: 8)
        bytes += bigEndian(UInt64(tableStart), width: 8)
        return bytes
    }

    private static func bigEndian(_ value: UInt64, width: Int) -> [UInt8] {
        (0..<width).reversed().map { UInt8(truncatingIfNeeded: value >> (8 * UInt64($0))) }
    }

    private static func marker(_ high: UInt8, _ count: Int) -> [UInt8] {
        if count < 15 { return [high << 4 | UInt8(count)] }
        return [high << 4 | 0x0F, 0x13] + bigEndian(UInt64(count), width: 8)
    }

    private static func encode(_ value: PropertyListValue, _ add: (PropertyListValue) -> Int) -> [UInt8] {
        func references(_ items: [PropertyListValue]) -> [UInt8] {
            items.flatMap { bigEndian(UInt64(add($0)), width: 2) }
        }
        switch value {
        case .null: return [0x00]
        case .bool(let flag): return [flag ? 0x09 : 0x08]
        case .integer(let number): return [0x13] + bigEndian(UInt64(bitPattern: number), width: 8)
        case .real(let number): return [0x23] + bigEndian(number.bitPattern, width: 8)
        case .date(let seconds): return [0x33] + bigEndian(seconds.bitPattern, width: 8)
        case .data(let bytes): return marker(0x4, bytes.count) + bytes
        case .string(let text):
            if text.utf8.allSatisfy({ $0 < 0x80 }) { return marker(0x5, text.utf8.count) + Array(text.utf8) }
            let units = Array(text.utf16)
            return marker(0x6, units.count) + units.flatMap { [UInt8($0 >> 8), UInt8($0 & 0xFF)] }
        case .uid(let index): return [0x87] + bigEndian(index, width: 8)
        case .array(let items): return marker(0xA, items.count) + references(items)
        case .set(let items): return marker(0xC, items.count) + references(items)
        case .dictionary(let entries):
            return marker(0xD, entries.count) + references(entries.map(\.key)) + references(entries.map(\.value))
        }
    }
}

/// Builds keyed archives the way an archiver lays them out.
final class ArchiveBuilder {
    private(set) var objects: [PropertyListValue] = [.string("$null")]
    private var classes: [String: UInt64] = [:]

    /// Reserves a slot, for objects that refer to each other.
    func reserve() -> UInt64 {
        objects.append(.null)
        return UInt64(objects.count - 1)
    }

    func set(_ slot: UInt64, _ value: PropertyListValue) {
        objects[Int(slot)] = value
    }

    func add(_ value: PropertyListValue) -> UInt64 {
        objects.append(value)
        return UInt64(objects.count - 1)
    }

    func classUID(_ hierarchy: [String]) -> PropertyListValue {
        if let uid = classes[hierarchy[0]] { return .uid(uid) }
        let uid = add(.dictionary([(.string("$classname"), .string(hierarchy[0])),
                                   (.string("$classes"), .array(hierarchy.map(PropertyListValue.string)))]))
        classes[hierarchy[0]] = uid
        return .uid(uid)
    }

    /// An archived object: its class and encoded keys.
    func object(_ hierarchy: [String], _ entries: [(String, PropertyListValue)]) -> PropertyListValue {
        .dictionary([(.string("$class"), classUID(hierarchy))] + entries.map { (.string($0.0), $0.1) })
    }

    func dictionary(_ entries: [(UInt64, UInt64)]) -> PropertyListValue {
        object(["NSMutableDictionary", "NSDictionary", "NSObject"], [
            ("NS.keys", .array(entries.map { .uid($0.0) })),
            ("NS.objects", .array(entries.map { .uid($0.1) })),
        ])
    }

    func bytes(top: [(String, UInt64)] = []) -> [UInt8] {
        PropertyListWriter.write(.dictionary([
            (.string("$archiver"), .string("NSKeyedArchiver")),
            (.string("$version"), .integer(100000)),
            (.string("$top"), .dictionary(top.map { (.string($0.0), .uid($0.1)) })),
            (.string("$objects"), .array(objects)),
        ]))
    }
}
