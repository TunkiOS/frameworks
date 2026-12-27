// Gestalt's table: numbers by selector. The standard selectors say what a Macintosh toolbox of the 64-bit age has;
// the rest are the program's own.

/// What Gestalt's calls can come to.
public enum GestaltStatus {
    public static let undefined: Int16 = -5551
    public static let duplicate: Int16 = -5552
}

public struct GestaltTable: Sendable {

    private var values: [UInt32: Int32] = [:]

    public init() {}

    /// A kind of processor, as Gestalt.h numbers it.
    public struct Processor: Sendable {
        public var architecture: Int32
        public var type: UInt32
        public var family: UInt32

        /// An Intel one, which has the four characters 'ixxx' for its type whatever it is.
        public static let intel = Processor(architecture: 10, type: code("ixxx"), family: code("ixxx"))
        public static let arm = Processor(architecture: 20, type: code("ax64"), family: code("arm "))
        /// A PowerPC G4, which runs every 32-bit program.
        public static let powerPC = Processor(architecture: 2, type: 0x10C, family: 0x10C)
    }

    /// The machine the standard answers tell of.
    public struct Machine: Sendable {
        public var version: (major: Int, minor: Int, fix: Int)
        public var memory: UInt64
        public var pageSize: Int
        public var cacheLine: Int
        public var processors: Int
        public var processor: Processor

        public init(version: (major: Int, minor: Int, fix: Int), memory: UInt64, pageSize: Int, cacheLine: Int, processors: Int, processor: Processor) {
            self.version = version
            self.memory = memory
            self.pageSize = pageSize
            self.cacheLine = cacheLine
            self.processors = processors
            self.processor = processor
        }
    }

    /// The standard answers for a machine.
    ///
    /// QUIRK: what the managers answer for their versions and features is what macOS 27.0 answers, most of it
    /// the same since Mac OS X 10.5. Observed there; pinned by TestGestalt.
    public init(machine: Machine) {
        for (selector, value) in Self.managers { values[Self.code(selector)] = value }
        let version = machine.version
        values[Self.code("sys1")] = Int32(version.major)
        values[Self.code("sys2")] = Int32(version.minor)
        values[Self.code("sys3")] = Int32(version.fix)
        values[Self.code("sysv")] = Self.packed(version)
        values[Self.code("ram ")] = Int32(clamping: machine.memory)
        values[Self.code("ramm")] = Int32(clamping: machine.memory >> 20)
        // The most whole pages a positive number can count.
        values[Self.code("lram")] = Int32(Int64(min(machine.memory, 0x7FFF_FFFF)) / 4096 * 4096)
        values[Self.code("pgsz")] = Int32(clamping: machine.pageSize)
        values[Self.code("csiz")] = Int32(clamping: machine.cacheLine)
        values[Self.code("cpus")] = Int32(clamping: machine.processors)
        values[Self.code("sysa")] = machine.processor.architecture
        values[Self.code("cput")] = Int32(bitPattern: machine.processor.type)
        values[Self.code("cpuf")] = Int32(bitPattern: machine.processor.family)
    }

    /// The system's version as 'sysv' has it: two decimal digits, and one each for the rest, which stop at 9.
    static func packed(_ version: (major: Int, minor: Int, fix: Int)) -> Int32 {
        Int32((version.major / 10 % 10) << 12 | (version.major % 10) << 8 | min(version.minor, 9) << 4 | min(version.fix, 9))
    }

    /// The number of a selector's four characters.
    static func code(_ text: StaticString) -> UInt32 {
        text.withUTF8Buffer { $0.reduce(0) { $0 << 8 | UInt32($1) } }
    }

    private static let managers: [(StaticString, Int32)] = [
        ("addr", 0x7), ("alis", 0x1C9), ("appr", 0x1), ("apvr", 0x300), ("ascv", 0x110_0280), ("ascr", 0x1),
        ("cbon", 0x160), ("cfrg", 0x1), ("cltn", 0x110_8000), ("cmta", 0x3), ("cmtc", 0x450), ("cmvr", 0x400),
        ("cntl", 0x1), ("cpkr", 0x300), ("cpnt", 0x8), ("copl", 0x9), ("ditl", 0x1), ("dlog", 0x5), ("dplv", 0x40000),
        ("dply", 0x99), ("drag", 0x3F), ("evnt", 0x17), ("fold", 0x11), ("fs  ", 0x3D332), ("help", 0), ("icon", 0x1F),
        ("menu", 0x7F), ("mmap", 0x1), ("nmgr", 0x1), ("os  ", 0xFE), ("powr", 0x1), ("pwrv", 0x220), ("qd  ", 0x330),
        ("qdrw", 0x2F), ("qdtx", 0x200), ("qdtf", 0x7F), ("rsrc", 0x3), ("rmbg", 0x11F), ("srta", 0x1), ("srtb", 0x300),
        ("srad", 0x4170_706C), ("stdf", 0), ("te  ", 0x6), ("teat", 0x9), ("thds", 0x7), ("tmgr", 0xE), ("tmTV", 0x152),
        ("tmTE", 0x1), ("tsmv", 0x240), ("ttsc", 0x3), ("uisv", 0x80000), ("uisf", 0x3F), ("vers", 0x7), ("vm  ", 0x11),
        ("wind", 0x1FF), ("xlat", 0),
    ]

    /// The answer for a selector.
    public subscript(selector: UInt32) -> Int32? { values[selector] }

    /// Adds an answer for a selector without one.
    public mutating func add(_ selector: UInt32, _ value: Int32) -> Int16 {
        guard values[selector] == nil else { return GestaltStatus.duplicate }
        values[selector] = value
        return 0
    }

    /// Changes a selector's answer.
    public mutating func replace(_ selector: UInt32, _ value: Int32) -> Int16 {
        guard values[selector] != nil else { return GestaltStatus.undefined }
        values[selector] = value
        return 0
    }

    /// Sets a selector's answer, whether it had one or not.
    public mutating func set(_ selector: UInt32, _ value: Int32) { values[selector] = value }

    /// Removes a selector.
    public mutating func remove(_ selector: UInt32) -> Int16 { values.removeValue(forKey: selector) == nil ? GestaltStatus.undefined : 0 }
}
