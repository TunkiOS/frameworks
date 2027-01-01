// A program's filter function, as a file dialog of the 32-bit
// NavigationServices asks it about each row: the item as a descriptor, and
// what the File Manager knows about it as a NavFileOrFolderInfo.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import GraphiteCore
import GraphiteNavigation

// CarbonCore's and AE's.
@_silgen_name("FSPathMakeRef")
private func makeReference(_ path: UnsafePointer<CChar>, _ reference: UnsafeMutableRawPointer, _ isDirectory: UnsafeMutablePointer<UInt8>?) -> Int32
@_silgen_name("FSGetCatalogInfo")
private func catalogInfo(_ reference: UnsafeRawPointer, _ which: UInt32, _ info: UnsafeMutableRawPointer?, _ name: UnsafeMutableRawPointer?,
                         _ spec: UnsafeMutableRawPointer?, _ parent: UnsafeMutableRawPointer?) -> Int16
@_silgen_name("AECreateDesc")
private func createDescriptor(_ type: UInt32, _ data: UnsafeRawPointer, _ size: Int, _ result: UnsafeMutableRawPointer) -> Int16
@_silgen_name("AEDisposeDesc")
private func dispose(_ descriptor: UnsafeMutableRawPointer) -> Int16

/// A NavObjectFilterProc: the item, its information, the program's own value and the list being filtered.
private typealias FilterProcedure = @convention(c) (UnsafeMutableRawPointer, UnsafeMutableRawPointer, UnsafeMutableRawPointer?, Int16) -> UInt8

/// typeFSS and typeFSRef, and the sizes of an FSSpec, an FSRef, an FSCatalogInfo and a NavFileOrFolderInfo.
private let specType: UInt32 = 0x6673_7320, referenceType: UInt32 = 0x6673_7266
private let specSize = 70, referenceSize = 80, catalogInfoSize = 144, itemInfoSize = 268
/// The node flags, the creation and content modification dates, both Finder informations, the valence and both
/// forks' sizes of an FSCatalogInfo.
private let wantedInfo: UInt32 = 0x0000_F862
/// kFSNodeLockedMask, and kNavFilteringBrowserList.
private let lockedFlag: UInt16 = 0x0001, browserList: Int16 = 0

/// A program's filter function and what it is called with.
struct NavigationFilter: Sendable {

    /// The NavObjectFilterUPP and the program's own value, as addresses.
    private let procedure: UInt, clientData: UInt
    /// Whether an item is given as an FSSpec, as the older calls give a reply's, or as an FSRef.
    private let givesSpecs: Bool

    /// nil with no function.
    init?(_ procedure: UnsafeMutableRawPointer?, clientData: UnsafeMutableRawPointer?, givesSpecs: Bool) {
        guard let procedure else { return nil }
        self.procedure = UInt(bitPattern: procedure)
        self.clientData = UInt(bitPattern: clientData)
        self.givesSpecs = givesSpecs
    }

    /// Asks the function about a row of the list: false for one to dim. A row that can't be described to it, as
    /// one that went while the list was read, is shown.
    func shows(_ entry: FileBrowserEntry) -> Bool {
        var reference = [UInt8](repeating: 0, count: referenceSize), spec = [UInt8](repeating: 0, count: specSize)
        var catalog = [UInt8](repeating: 0, count: catalogInfoSize)
        guard makeReference(entry.path, &reference, nil) == 0, catalogInfo(reference, wantedInfo, &catalog, nil, &spec, nil) == 0 else {
            return true
        }
        var descriptor = [UInt32](repeating: 0, count: 2)
        let made = givesSpecs ? createDescriptor(specType, spec, specSize, &descriptor)
            : createDescriptor(referenceType, reference, referenceSize, &descriptor)
        guard made == 0 else { return true }
        defer { _ = dispose(&descriptor) }
        var info = Self.itemInfo(catalog, isFolder: entry.isContainer)
        let call = unsafeBitCast(UnsafeMutableRawPointer(bitPattern: procedure), to: FilterProcedure.self)
        return descriptor.withUnsafeMutableBytes { item in
            info.withUnsafeMutableBytes { call(item.baseAddress!, $0.baseAddress!, UnsafeMutableRawPointer(bitPattern: clientData), browserList) }
        } != 0
    }

    /// A NavFileOrFolderInfo from an FSCatalogInfo. After the version, at 2 are whether it is a folder and whether
    /// it is visible, which a listed row is; the dates in seconds at 4 and 8; then a file's lock, open forks,
    /// sizes and Finder information from 12, or a folder's sharing, access, count and Finder information.
    private static func itemInfo(_ catalog: [UInt8], isFolder: Bool) -> [UInt8] {
        var info = [UInt8](repeating: 0, count: itemInfoSize)
        info[2] = isFolder ? 1 : 0
        info[3] = 1
        // A UTCDateTime's seconds are 48 bits, the low 32 two bytes in; the dates are at 16 and 24.
        info.replaceSubrange(4 ..< 8, with: catalog[18 ..< 22])
        info.replaceSubrange(8 ..< 12, with: catalog[26 ..< 30])
        let isLocked = catalog.withUnsafeBytes { $0.load(as: UInt16.self) } & lockedFlag != 0
        if isFolder {
            // Readable, and writeable unless locked; not shared, and no volume's mount is told from here.
            info[15] = 1
            info[16] = isLocked ? 0 : 1
            // The valence, at 136, and the Finder information, at 72 and 88.
            info.replaceSubrange(18 ..< 22, with: catalog[136 ..< 140])
            info.replaceSubrange(22 ..< 54, with: catalog[72 ..< 104])
        } else {
            info[12] = isLocked ? 1 : 0
            info.replaceSubrange(16 ..< 20, with: size(catalog, at: 104))
            info.replaceSubrange(20 ..< 24, with: size(catalog, at: 120))
            info.replaceSubrange(24 ..< 56, with: catalog[72 ..< 104])
        }
        return info
    }

    /// A fork's 64-bit logical size as the 32 bits the information has room for, the most it can say for more.
    private static func size(_ catalog: [UInt8], at offset: Int) -> [UInt8] {
        let whole = catalog.withUnsafeBytes { $0.loadUnaligned(fromByteOffset: offset, as: UInt64.self) }
        return withUnsafeBytes(of: UInt32(clamping: whole)) { Array($0) }
    }
}
#endif
