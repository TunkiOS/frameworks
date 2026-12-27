// Searching the catalog: what an item must be like, and calls that go on
// where the one before stopped.
import Foundation
import GraphiteCore
import GraphiteFiles
import Synchronization

/// What a search asks for, or what an item has: all that can be compared.
struct CatalogValues {
    /// Bit 0 for a locked item, bit 4 for a folder.
    var attributes: UInt8 = 0
    /// Finder information in the machine's order.
    var finderInfo = [UInt8](repeating: 0, count: 32)
    /// The data fork's size and its size on disk, then the resource fork's.
    var sizes: [Int64] = [0, 0, 0, 0]
    /// Local seconds since 1904: made, changed, backed up, attributes changed, read.
    var dates: [Int64] = [0, 0, 0, 0, 0]
    var parent: UInt32 = 0, node: UInt32 = 0, valence: UInt32 = 0
    var owner: UInt32 = 0, group: UInt32 = 0, mode: UInt16 = 0

    init() {}

    init(_ info: CatalogInfo) {
        attributes = (info.isDirectory ? 0x10 : 0) | (info.isLocked ? 1 : 0)
        finderInfo = CatalogRecord.machineOrder(info.finderInfo.bytes, isDirectory: info.isDirectory)
        sizes = [info.dataLogicalSize, info.dataPhysicalSize, info.resourceLogicalSize, info.resourcePhysicalSize].map(Int64.init(_:))
        dates = [info.created, info.contentModified, MacDate(seconds: 0), info.attributeModified, info.accessed].map(\.seconds)
        parent = info.parentID.rawValue
        node = info.nodeID
        valence = info.valence
        owner = info.ownerID
        group = info.groupID
        mode = info.mode
    }

    /// The values in a block for catalog information.
    init(_ block: FileBlock) {
        attributes = block[.attributes]
        finderInfo = block.bytes(at: FileBlock.finderInfo) + block.bytes(at: FileBlock.extendedFinderInfo)
        sizes = [block[.dataSize], block[.dataPhysicalSize], block[.resourceSize], block[.resourcePhysicalSize]].map { Int64($0) }
        dates = [block[.created], block[.modified], block[.backedUp]].map { Int64($0) } + [0, 0]
        parent = UInt32(bitPattern: block[.parent])
        valence = UInt32(block[.itemCount])
    }
}

/// What the items that a search finds are like.
public struct CatalogCriteria {

    /// Which values count. Those of files and of folders share most bits.
    struct Fields: OptionSet {
        var rawValue: UInt32
        static let partOfName = Fields(rawValue: 0x1), name = Fields(rawValue: 0x2), attributes = Fields(rawValue: 0x4)
        static let finderInfo = Fields(rawValue: 0x8), valence = Fields(rawValue: 0x10)
        static let parent = Fields(rawValue: 0x2000), extendedFinderInfo = Fields(rawValue: 0x1000)
        static let not = Fields(rawValue: 0x4000), node = Fields(rawValue: 0x8000), permissions = Fields(rawValue: 0x4_0000)
        static let names: Fields = [.partOfName, .name]
        /// The bits of the sizes and of the dates, in the order that the values have them.
        static let sizes = [0x20, 0x40, 0x80, 0x100].map { Fields(rawValue: $0) }
        static let dates = [0x200, 0x400, 0x800, 0x1_0000, 0x2_0000].map { Fields(rawValue: $0) }
        /// Those that blocks have, and those that there are at all.
        static let ofBlocks = Fields(rawValue: 0x7FFF), known = Fields(rawValue: 0x7_FFFF)
    }

    private let fields: Fields
    private let name: String
    private let lower: CatalogValues?, upper: CatalogValues?

    init(_ fields: Fields, name: String, lower: CatalogValues?, upper: CatalogValues?) throws(MacError) {
        guard Fields.known.isSuperset(of: fields) else { throw .parameter }
        // Values other than the name need both records.
        guard fields.subtracting([.partOfName, .name, .not]).isEmpty || lower != nil && upper != nil else { throw .parameter }
        self.fields = fields
        self.name = name.lowercased()
        self.lower = lower
        self.upper = upper
    }

    /// The search that an FSSearchParams' bits, name and two FSCatalogInfo records describe.
    public init(bits: UInt32, name: [UInt16], lower: UnsafeRawPointer?, upper: UnsafeRawPointer?) throws(MacError) {
        try self.init(Fields(rawValue: bits), name: String(decoding: name, as: UTF16.self), lower: lower.map(CatalogRecord.values), upper: upper.map(CatalogRecord.values))
    }

    /// Whether an item is one that is looked for.
    ///
    /// Numbers and dates are between the lower and the upper value. Of the others, the bits that are set in the upper value are as in the lower.
    func matches(name itemName: String, _ info: CatalogInfo) -> Bool {
        var answers: [Bool] = []
        let itemName = itemName.lowercased(), item = CatalogValues(info)
        if fields.contains(.partOfName) { answers.append(name.isEmpty || itemName.contains(name)) }
        if fields.contains(.name) { answers.append(itemName == name) }
        if let lower, let upper {
            func masked<T: FixedWidthInteger>(_ value: T, _ wanted: T, _ mask: T) -> Bool { (value ^ wanted) & mask == 0 }
            func masked(_ range: Range<Int>) -> Bool { range.allSatisfy { masked(item.finderInfo[$0], lower.finderInfo[$0], upper.finderInfo[$0]) } }
            func within<T: Comparable>(_ value: T, _ low: T, _ high: T) -> Bool { low <= value && value <= high }
            if fields.contains(.attributes) { answers.append(masked(item.attributes, lower.attributes, upper.attributes & 0x11)) }
            if fields.contains(.finderInfo) { answers.append(masked(0..<16)) }
            if fields.contains(.extendedFinderInfo) { answers.append(masked(16..<32)) }
            for (index, field) in Fields.sizes.enumerated() where fields.contains(field) {
                answers.append(!info.isDirectory && within(item.sizes[index], lower.sizes[index], upper.sizes[index]))
            }
            for (index, field) in Fields.dates.enumerated() where fields.contains(field) {
                answers.append(within(item.dates[index], lower.dates[index], upper.dates[index]))
            }
            if fields.contains(.valence) { answers.append(info.isDirectory && within(item.valence, lower.valence, upper.valence)) }
            if fields.contains(.parent) { answers.append(within(item.parent, lower.parent, upper.parent)) }
            if fields.contains(.node) { answers.append(within(item.node, lower.node, upper.node)) }
            if fields.contains(.permissions) {
                answers.append(masked(item.owner, lower.owner, upper.owner) && masked(item.group, lower.group, upper.group) && masked(item.mode, lower.mode, upper.mode))
            }
        }
        // The other way round, an item that has any of it isn't found.
        return fields.contains(.not) ? !answers.contains(true) : !answers.contains(false)
    }
}

extension FolderWalk {

    /// Goes on until so many items are found, the time is over or there are no more, which is false.
    ///
    /// A time above 0 is milliseconds, one below it microseconds, and 0 is as long as it takes. One item at least is looked at.
    mutating func search(_ criteria: CatalogCriteria, in files: FileSystem, atMost maximum: Int, time: Int32, _ found: (_ path: String, _ info: CatalogInfo) -> Void) -> Bool {
        let limit: Duration? = time == 0 ? nil : time > 0 ? .milliseconds(Int64(time)) : .microseconds(-Int64(time)), start = ContinuousClock.now
        var count = 0
        while count < maximum {
            guard let path = next(in: files) else { return false }
            if let info = try? files.catalogInfo(at: path), criteria.matches(name: ReferencedFiles.name(of: path).replacingOccurrences(of: ":", with: "/"), info) {
                found(path, info)
                count += 1
            }
            if let limit, ContinuousClock.now - start >= limit { break }
        }
        return true
    }
}

extension ReferencedFiles {

    /// Goes on through a folder's items to those that a search is for. After the last errFSNoMoreItems is thrown.
    public func search(_ items: FolderItems, for criteria: CatalogCriteria, atMost maximum: Int, time: Int32, _ found: (_ path: String) -> Void) throws(MacError) {
        guard items.walk.search(criteria, in: files, atMost: maximum, time: time, { path, _ in found(path) }) else { throw .noMoreItems }
    }
}

/// PBCatSearch, whose blocks have the number of a search that isn't over.
public final class CatalogSearches: Sendable {

    public static let shared = CatalogSearches(ClassicFiles.shared, top: "/")

    /// How many searches a program can leave before their end.
    private static let limit = 16

    private struct State {
        var last: Int32 = 0
        var walks: [Int32: FolderWalk] = [:]
    }

    private let classic: ClassicFiles
    private let top: String
    private let state = Mutex(State())

    init(_ classic: ClassicFiles, top: String) {
        self.classic = classic
        self.top = top
    }

    /// eofErr after the last item, and catChangedErr for a search that isn't known any more, which then starts again.
    public func search(_ block: FileBlock) -> Int16 {
        block[SearchField.actual] = 0
        guard classic.isVolume(block[.volume], or: block.string(.name)) else { return -35 }
        let maximum = block[SearchField.maximum], number = block[SearchField.position]
        guard maximum > 0, let matches = block.pointer(SearchField.matches) else { return -50 }
        do throws(MacError) {
            let fields = CatalogCriteria.Fields(rawValue: block[SearchField.bits])
            guard CatalogCriteria.Fields.ofBlocks.isSuperset(of: fields) else { throw .parameter }
            let lower = block.block(SearchField.lower), upper = block.block(SearchField.upper)
            guard fields.isDisjoint(with: .names) || lower != nil else { throw .parameter }
            let criteria = try CatalogCriteria(fields, name: lower?.string(.name).string ?? "", lower: lower.map { CatalogValues($0) }, upper: upper.map { CatalogValues($0) })
            let known = number == 0 ? nil : state.withLock { $0.walks.removeValue(forKey: number) }
            guard number == 0 || known != nil else {
                block[SearchField.position] = 0
                return -1304
            }
            var walk: FolderWalk
            if let known { walk = known } else { walk = try FolderWalk(top, goesDeeper: true, in: classic.files) }
            var count = 0
            let goesOn = walk.search(criteria, in: classic.files, atMost: Int(maximum), time: block[SearchField.time]) { path, _ in
                classic.files.spec(forPath: path).store(in: matches + count * FileSpec.recordSize)
                count += 1
            }
            block[SearchField.actual] = Int32(count)
            guard goesOn else {
                block[SearchField.position] = 0
                return -39
            }
            block[SearchField.position] = keep(walk)
            return 0
        } catch {
            return Int16(truncatingIfNeeded: error.code)
        }
    }

    private func keep(_ walk: FolderWalk) -> Int32 {
        state.withLock { state in
            if state.walks.count >= Self.limit, let oldest = state.walks.keys.min() { state.walks[oldest] = nil }
            state.last += 1
            state.walks[state.last] = walk
            return state.last
        }
    }
}
