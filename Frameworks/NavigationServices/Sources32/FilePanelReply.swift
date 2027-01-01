// What a file dialog of the 32-bit NavigationServices answers a program
// with, and where a program tells it to start: paths on one side, and on the
// other the File Manager's references and the Apple Event Manager's
// descriptors, both made through CarbonCore's and AE's own calls.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import GraphiteCore
import GraphiteNavigation

// CarbonCore's, AE's and Core Foundation's.
@_silgen_name("FSPathMakeRef")
private func makeReference(_ path: UnsafePointer<CChar>, _ reference: UnsafeMutableRawPointer, _ isDirectory: UnsafeMutablePointer<UInt8>?) -> Int32
@_silgen_name("FSRefMakePath")
private func makePath(_ reference: UnsafeRawPointer, _ path: UnsafeMutablePointer<UInt8>, _ size: UInt32) -> Int32
@_silgen_name("FSGetCatalogInfo")
private func catalogInfo(_ reference: UnsafeRawPointer, _ which: UInt32, _ info: UnsafeMutableRawPointer?, _ name: UnsafeMutableRawPointer?,
                         _ spec: UnsafeMutableRawPointer?, _ parent: UnsafeMutableRawPointer?) -> Int16
@_silgen_name("FSpMakeFSRef")
private func makeReference(fromSpec spec: UnsafeRawPointer, _ reference: UnsafeMutableRawPointer) -> Int16
@_silgen_name("AECreateDesc")
private func createDescriptor(_ type: UInt32, _ data: UnsafeRawPointer, _ size: Int, _ result: UnsafeMutableRawPointer) -> Int16
@_silgen_name("AECreateList")
private func createList(_ factoring: UnsafeRawPointer?, _ factoredSize: Int, _ isRecord: Int32, _ list: UnsafeMutableRawPointer) -> Int16
@_silgen_name("AEPutPtr")
private func put(_ list: UnsafeMutableRawPointer, _ index: Int, _ type: UInt32, _ data: UnsafeRawPointer, _ size: Int) -> Int16
@_silgen_name("AEGetDescDataSize")
private func dataSize(_ descriptor: UnsafeRawPointer) -> Int
@_silgen_name("AEGetDescData")
private func data(_ descriptor: UnsafeRawPointer, _ data: UnsafeMutableRawPointer, _ maximumSize: Int) -> Int16
@_silgen_name("AECoerceDesc")
private func coerce(_ descriptor: UnsafeRawPointer, _ type: UInt32, _ result: UnsafeMutableRawPointer) -> Int16
@_silgen_name("AECountItems")
private func countItems(_ list: UnsafeRawPointer, _ count: UnsafeMutablePointer<Int>) -> Int16
@_silgen_name("AEGetNthDesc")
private func item(_ list: UnsafeRawPointer, _ index: Int, _ type: UInt32, _ keyword: UnsafeMutablePointer<UInt32>?,
                  _ result: UnsafeMutableRawPointer) -> Int16
@_silgen_name("AEDisposeDesc")
private func dispose(_ descriptor: UnsafeMutableRawPointer) -> Int16
@_silgen_name("CFStringCreateWithCString")
private func makeString(_ allocator: UnsafeRawPointer?, _ text: UnsafePointer<CChar>, _ encoding: UInt32) -> UnsafeMutableRawPointer?

/// typeFSS and typeFSRef, and the sizes of an FSSpec, an FSRef and an FSCatalogInfo.
private let specType: UInt32 = 0x6673_7320, referenceType: UInt32 = 0x6673_7266
private let specSize = 70, referenceSize = 80, catalogInfoSize = 144
/// kFSCatInfoVolume and kFSCatInfoNodeID, and where an FSCatalogInfo keeps them.
private let volumeAndNodeID: UInt32 = 0x0000_0014, volumeOffset = 2, nodeIDOffset = 8
/// kCFStringEncodingUTF8.
private let utf8: UInt32 = 0x0800_0100

/// A path's FSRef; nil for a path that names nothing.
private func reference(ofPath path: String) -> [UInt8]? {
    var made = [UInt8](repeating: 0, count: referenceSize)
    return makeReference(path, &made, nil) == 0 ? made : nil
}

/// The FSSpec of what an FSRef names.
private func spec(of reference: [UInt8]) -> [UInt8]? {
    var made = [UInt8](repeating: 0, count: specSize)
    return catalogInfo(reference, 0, nil, nil, &made, nil) == 0 ? made : nil
}

/// The FSSpec of a name in a folder, whether or not there is such a file: the folder's volume and ID, then the
/// name as a Pascal string in Mac OS Roman.
private func spec(ofName name: String, inFolder folder: [UInt8]) -> [UInt8]? {
    var info = [UInt8](repeating: 0, count: catalogInfoSize)
    guard catalogInfo(folder, volumeAndNodeID, &info, nil, nil, nil) == 0 else { return nil }
    var made = [UInt8](repeating: 0, count: specSize)
    made.replaceSubrange(0 ..< 2, with: info[volumeOffset ..< volumeOffset + 2])
    made.replaceSubrange(2 ..< 6, with: info[nodeIDOffset ..< nodeIDOffset + 4])
    let bytes = name.map { MacRoman.byte($0) ?? UInt8(ascii: "?") }.prefix(63)
    made[6] = UInt8(bytes.count)
    made.replaceSubrange(7 ..< 7 + bytes.count, with: bytes)
    return made
}

/// The folder a program's descriptor names, as a path: one of type 'fss ' or 'fsrf', or one that can be coerced
/// to an FSRef. nil for none, and for what names no folder.
func folderPath(ofDescriptor descriptor: UnsafeRawPointer?) -> String? {
    guard let descriptor else { return nil }
    var found = [UInt8](repeating: 0, count: referenceSize)
    let type = descriptor.loadUnaligned(as: UInt32.self)
    if type == referenceType, dataSize(descriptor) == referenceSize {
        guard data(descriptor, &found, referenceSize) == 0 else { return nil }
    } else if type == specType, dataSize(descriptor) == specSize {
        var held = [UInt8](repeating: 0, count: specSize)
        guard data(descriptor, &held, specSize) == 0, makeReference(fromSpec: held, &found) == 0 else { return nil }
    } else {
        var coerced = [UInt32](repeating: 0, count: 2)
        guard coerce(descriptor, referenceType, &coerced) == 0 else { return nil }
        defer { _ = dispose(&coerced) }
        guard dataSize(coerced) == referenceSize, data(coerced, &found, referenceSize) == 0 else { return nil }
    }
    var path = [UInt8](repeating: 0, count: 4096)
    guard makePath(found, &path, UInt32(path.count)) == 0 else { return nil }
    return String(decoding: path.prefix { $0 != 0 }, as: UTF8.self)
}

/// Fills a NavReplyRecord in with how a file dialog ended, and answers whether the record is a valid one. The
/// selection is a list of FSSpecs for the older calls, which name a file to save by its own FSSpec, and of
/// FSRefs for a dialog reference, which names the folder to save in and gives the name as a CFString at 24. A
/// canceled dialog, and one whose items can't be named, leaves a canceled record.
@discardableResult
func fillReply(_ reply: UnsafeMutableRawPointer, with result: FilePanelResult, asSpecs: Bool) -> Bool {
    fillCanceledReply(reply)
    guard result.action != .cancel, !result.paths.isEmpty else { return false }
    var items: [[UInt8]] = []
    for path in result.paths {
        guard let found = reference(ofPath: path) else { return false }
        if !asSpecs {
            items.append(found)
        } else if result.action == .saveAs {
            guard let named = spec(ofName: result.fileName, inFolder: found) else { return false }
            items.append(named)
        } else {
            guard let named = spec(of: found) else { return false }
            items.append(named)
        }
    }
    // The selection, an AEDescList, is at 6.
    let selection = reply + 6
    guard createList(nil, 0, 0, selection) == 0 else {
        fillCanceledReply(reply)
        return false
    }
    for (index, item) in items.enumerated() {
        guard put(selection, index + 1, asSpecs ? specType : referenceType, item, item.count) == 0 else {
            _ = dispose(selection)
            fillCanceledReply(reply)
            return false
        }
    }
    // validRecord at 2, replacing at 3, isStationery at 4; the key script at 14 is smRoman, zero.
    reply.storeBytes(of: 1, toByteOffset: 2, as: UInt8.self)
    reply.storeBytes(of: result.isReplacing ? 1 : 0, toByteOffset: 3, as: UInt8.self)
    reply.storeBytes(of: result.isStationery ? 1 : 0, toByteOffset: 4, as: UInt8.self)
    if result.action == .saveAs, !asSpecs {
        reply.storeBytes(of: UInt(bitPattern: makeString(nil, result.fileName, utf8)), toByteOffset: 24, as: UInt.self)
    }
    return true
}

/// Makes an AEDesc of the item at a path, an FSSpec or an FSRef, which the caller disposes of. False, with
/// nothing made, for a path that names nothing.
func makeDescriptor(_ descriptor: UnsafeMutableRawPointer, ofPath path: String, asSpec: Bool) -> Bool {
    guard let found = reference(ofPath: path), let item = asSpec ? spec(of: found) : found else { return false }
    return createDescriptor(asSpec ? specType : referenceType, item, item.count, descriptor) == 0
}

/// Makes an AEDescList of the items at some paths, FSSpecs or FSRefs, which the caller disposes of: an empty list
/// for no paths. A path that names nothing is left out.
func makeList(_ list: UnsafeMutableRawPointer, ofPaths paths: [String], asSpecs: Bool) -> Bool {
    guard createList(nil, 0, 0, list) == 0 else { return false }
    var count = 0
    for path in paths {
        guard let found = reference(ofPath: path), let item = asSpecs ? spec(of: found) : found,
              put(list, count + 1, asSpecs ? specType : referenceType, item, item.count) == 0 else { continue }
        count += 1
    }
    return true
}

/// The paths of the items a program's list names, each as folderPath(ofDescriptor:) reads one. An item that
/// names nothing is left out; a descriptor that isn't a list counts as the one item.
func paths(ofList list: UnsafeRawPointer) -> [String] {
    var count = 0
    guard countItems(list, &count) == 0 else { return folderPath(ofDescriptor: list).map { [$0] } ?? [] }
    var found: [String] = []
    for index in 0 ..< max(count, 0) {
        var held = [UInt32](repeating: 0, count: 2)
        // typeWildCard: the item as it is.
        guard item(list, index + 1, 0x2A2A_2A2A, nil, &held) == 0 else { continue }
        if let path = folderPath(ofDescriptor: held) { found.append(path) }
        _ = dispose(&held)
    }
    return found
}

/// Gives a body a descriptor of the item at a path, an FSSpec or an FSRef, for as long as it runs. The body isn't
/// run for a path that names nothing.
func withDescriptor(ofPath path: String, asSpec: Bool, _ body: (UnsafeMutableRawPointer) -> Void) {
    var descriptor = [UInt32](repeating: 0, count: 2)
    guard makeDescriptor(&descriptor, ofPath: path, asSpec: asSpec) else { return }
    descriptor.withUnsafeMutableBytes { body($0.baseAddress!) }
    _ = dispose(&descriptor)
}

/// Gives a body a list of descriptors of the items at some paths, FSSpecs or FSRefs, for as long as it runs: an
/// empty list for no paths. A path that names nothing is left out.
func withList(ofPaths paths: [String], asSpecs: Bool, _ body: (UnsafeMutableRawPointer) -> Void) {
    var list = [UInt32](repeating: 0, count: 2)
    guard makeList(&list, ofPaths: paths, asSpecs: asSpecs) else { return }
    list.withUnsafeMutableBytes { body($0.baseAddress!) }
    _ = dispose(&list)
}

/// A new CFString of text, which the caller releases.
func makeStringReference(_ text: String) -> UnsafeMutableRawPointer? {
    makeString(nil, text, utf8)
}
#endif
