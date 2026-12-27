// The File Manager's parameter blocks in the memory of a 32-bit program. All
// start alike; what is after the volume's number depends on the call. Their
// numbers are in the machine's order and two bytes apart at the least.
import GraphiteCore
import GraphiteFiles

/// A parameter block.
public struct FileBlock {

    /// A place in a block, and what is there.
    public struct Field<Value: BitwiseCopyable>: Sendable {
        let offset: Int
        public init(_ offset: Int) { self.offset = offset }
    }

    /// Finds what an address in a block is of. A program's addresses are its
    /// own memory's; a test's are where it has put things.
    public typealias Memory = (UInt32) -> UnsafeMutableRawPointer?

    public let base: UnsafeMutableRawPointer
    private let memory: Memory

    public init(_ base: UnsafeMutableRawPointer, memory: @escaping Memory = { UnsafeMutableRawPointer(bitPattern: UInt($0)) }) {
        self.base = base
        self.memory = memory
    }

    public subscript<Value>(_ field: Field<Value>) -> Value {
        get { base.loadUnaligned(fromByteOffset: field.offset, as: Value.self) }
        nonmutating set { base.storeBytes(of: newValue, toByteOffset: field.offset, as: Value.self) }
    }

    /// What an address in the block is of; nothing for 0.
    func pointer(_ field: Field<UInt32>) -> UnsafeMutableRawPointer? {
        let address = self[field]
        return address == 0 ? nil : memory(address)
    }

    /// A Pascal string that the block has the address of, empty for none.
    func string(_ field: Field<UInt32>) -> PascalString {
        guard let string = pointer(field) else { return PascalString() }
        return PascalString(bytes: Array(UnsafeRawBufferPointer(start: string + 1, count: Int(string.load(as: UInt8.self)))))
    }

    /// Answers a name at the address the block has for it, if it has one.
    func store(_ name: PascalString, atMost length: Int) {
        store(name, atMost: length, at: .name)
    }

    /// Answers a string at another address the block has.
    func store(_ name: PascalString, atMost length: Int, at field: Field<UInt32>) {
        guard let string = pointer(field) else { return }
        let bytes = name.bytes.prefix(length)
        string.storeBytes(of: UInt8(bytes.count), as: UInt8.self)
        for (index, byte) in bytes.enumerated() { string.storeBytes(of: byte, toByteOffset: 1 + index, as: UInt8.self) }
    }

    /// The block that this one has the address of.
    func block(_ field: Field<UInt32>) -> FileBlock? { pointer(field).map { FileBlock($0, memory: memory) } }

    /// Makes a call with a block, whose result is then the call's. Calls are
    /// done when they return, in the same thread.
    ///
    /// QUIRK: one that needn't be waited for answers noErr whatever became of
    /// it, which is in the block when its completion routine is called.
    /// Observed on Mac OS 9.2.2, recorded in Graphite's
    /// ReferenceTests/Retro68/FileManagerBlocks; pinned by FileBlockTests.
    public static func perform(_ block: UnsafeMutableRawPointer?, asynchronously: Bool, _ call: (FileBlock) -> Int16,
                               completion: (_ block: UnsafeMutableRawPointer, _ routine: UInt32) -> Void = { _, _ in }) -> Int16 {
        guard let block = block.map({ FileBlock($0) }) else { return -50 }
        return block.perform(asynchronously: asynchronously, call, completion: completion)
    }

    func perform(asynchronously: Bool, _ call: (FileBlock) -> Int16,
                 completion: (_ block: UnsafeMutableRawPointer, _ routine: UInt32) -> Void = { _, _ in }) -> Int16 {
        // ioInProgress, until it is done.
        if asynchronously { self[.result] = 1 }
        let result = call(self)
        self[.result] = result
        guard asynchronously else { return result }
        let routine = self[.completion]
        if routine != 0 { completion(base, routine) }
        return 0
    }
}

// MARK: Every block's

extension FileBlock.Field where Value == UInt32 {
    static var completion: Self { Self(12) }
    static var name: Self { Self(18) }
}

extension FileBlock.Field where Value == Int16 {
    static var result: Self { Self(16) }
    static var volume: Self { Self(22) }
    /// An open file.
    static var reference: Self { Self(24) }
}

// MARK: Reading and writing

extension FileBlock.Field where Value == Int8 {
    static var permission: Self { Self(27) }
}

extension FileBlock.Field where Value == UInt32 {
    /// A number for some calls and an address for others.
    static var miscellaneous: Self { Self(28) }
    static var buffer: Self { Self(32) }
}

extension FileBlock.Field where Value == Int32 {
    static var requestCount: Self { Self(36) }
    static var actualCount: Self { Self(40) }
    static var positionOffset: Self { Self(46) }
}

extension FileBlock.Field where Value == UInt16 {
    static var positionMode: Self { Self(44) }
}

// MARK: Files and folders

extension FileBlock.Field where Value == Int16 {
    static var directoryIndex: Self { Self(28) }
    static var denyModes: Self { Self(26) }
}

extension FileBlock.Field where Value == UInt8 {
    static var attributes: Self { Self(30) }
    static var access: Self { Self(31) }
}

extension FileBlock.Field where Value == Int32 {
    /// The folder a name is in, for most calls; then the item's own number.
    static var folder: Self { Self(48) }
    static var dataSize: Self { Self(54) }
    static var dataPhysicalSize: Self { Self(58) }
    static var resourceSize: Self { Self(64) }
    static var resourcePhysicalSize: Self { Self(68) }
    static var parent: Self { Self(100) }
    static var clumpSize: Self { Self(104) }
    /// Where an item is to be moved, or the folder of the second of two.
    static var newFolder: Self { Self(36) }
    static var fileID: Self { Self(54) }
}

extension FileBlock.Field where Value == UInt16 {
    static var dataBlock: Self { Self(52) }
    static var resourceBlock: Self { Self(62) }
    static var itemCount: Self { Self(52) }
}

extension FileBlock.Field where Value == UInt32 {
    static var created: Self { Self(72) }
    static var modified: Self { Self(76) }
    static var backedUp: Self { Self(80) }
    /// The name of the folder an item goes into, or of the second of two.
    static var newName: Self { Self(28) }
}

extension FileBlock {
    static let finderInfo = 32, extendedFinderInfo = 84

    /// Sixteen bytes of Finder information, in the machine's order.
    func bytes(at offset: Int) -> [UInt8] { Array(UnsafeRawBufferPointer(start: base + offset, count: 16)) }

    func setBytes(_ bytes: some Collection<UInt8>, at offset: Int) {
        for (index, byte) in bytes.enumerated() { base.storeBytes(of: byte, toByteOffset: offset + index, as: UInt8.self) }
    }
}

// MARK: Open files

/// The offsets of what a block for PBGetFCBInfo has.
enum OpenFileField {
    static let index = FileBlock.Field<Int16>(28)
    static let node = FileBlock.Field<UInt32>(32)
    static let flags = FileBlock.Field<UInt16>(36), block = FileBlock.Field<UInt16>(38)
    static let size = FileBlock.Field<Int32>(40), physicalSize = FileBlock.Field<Int32>(44), position = FileBlock.Field<Int32>(48)
    static let volume = FileBlock.Field<Int16>(52)
    static let clumpSize = FileBlock.Field<Int32>(54), parent = FileBlock.Field<Int32>(58)
}

// MARK: Volumes

/// The offsets of what a block about a volume has.
enum VolumeField {
    static let index = FileBlock.Field<Int16>(28)
    static let created = FileBlock.Field<UInt32>(30), modified = FileBlock.Field<UInt32>(34)
    static let attributes = FileBlock.Field<UInt16>(38), files = FileBlock.Field<UInt16>(40), bitmap = FileBlock.Field<UInt16>(42)
    static let allocation = FileBlock.Field<UInt16>(44), blocks = FileBlock.Field<UInt16>(46)
    static let blockSize = FileBlock.Field<UInt32>(48), clumpSize = FileBlock.Field<UInt32>(52)
    static let firstBlock = FileBlock.Field<UInt16>(56)
    static let nextNode = FileBlock.Field<UInt32>(58)
    static let freeBlocks = FileBlock.Field<UInt16>(62), signature = FileBlock.Field<UInt16>(64)
    static let drive = FileBlock.Field<Int16>(66), driver = FileBlock.Field<Int16>(68), system = FileBlock.Field<Int16>(70)
    static let backedUp = FileBlock.Field<UInt32>(72)
    static let sequence = FileBlock.Field<UInt16>(76)
    static let writes = FileBlock.Field<UInt32>(78), allFiles = FileBlock.Field<UInt32>(82), allFolders = FileBlock.Field<UInt32>(86)
    static let finderInfo = 90
    /// In the longer block only.
    static let totalBytes = FileBlock.Field<UInt64>(122), freeBytes = FileBlock.Field<UInt64>(130)
}

/// The offsets of what a block for the default folder has.
enum WorkingFolderField {
    static let process = FileBlock.Field<UInt32>(28)
    static let volume = FileBlock.Field<Int16>(32)
}

// MARK: Ranges, sharing and searching

/// The offsets of what a block for a range of an open file has.
enum LargeRangeField {
    static let reference = FileBlock.Field<Int16>(18), count = FileBlock.Field<UInt64>(20)
    static let mode = FileBlock.Field<UInt16>(28), offset = FileBlock.Field<Int64>(30), start = FileBlock.Field<UInt64>(38)
}

/// The offsets of what a block for who may do what with an item has.
enum AccessField {
    static let owner = FileBlock.Field<UInt32>(36), group = FileBlock.Field<UInt32>(40), rights = FileBlock.Field<UInt32>(44)
}

/// The offsets of what a block for the names of users and groups has.
enum AccountField {
    static let kind = FileBlock.Field<Int16>(26), name = FileBlock.Field<UInt32>(28), id = FileBlock.Field<UInt32>(32)
}

/// The offsets of what a block for searching the catalog has.
enum SearchField {
    static let matches = FileBlock.Field<UInt32>(24), maximum = FileBlock.Field<Int32>(28), actual = FileBlock.Field<Int32>(32)
    static let bits = FileBlock.Field<UInt32>(36), lower = FileBlock.Field<UInt32>(40), upper = FileBlock.Field<UInt32>(44)
    static let time = FileBlock.Field<Int32>(48), position = FileBlock.Field<Int32>(52)
}

/// The offsets of what a block for a desktop database has.
enum DesktopField {
    static let index = FileBlock.Field<Int16>(26), information = FileBlock.Field<UInt32>(28)
    static let iconKind = FileBlock.Field<UInt8>(45)
    static let creator = FileBlock.Field<UInt32>(52), type = FileBlock.Field<UInt32>(56)
    static let size = FileBlock.Field<Int32>(64), physicalSize = FileBlock.Field<Int32>(68), application = FileBlock.Field<Int32>(100)
}
