// AVLTree.h: trees of a program's items, over CarbonCorePrivate's BalancedTree. The Apple-platform library has none.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import CarbonCorePrivate

public typealias CompareItems = @convention(c) (UnsafeMutableRawPointer?, UnsafeRawPointer?, UnsafeRawPointer?, UInt16) -> Int32
public typealias ItemSize = @convention(c) (UnsafeMutableRawPointer?, UnsafeRawPointer?) -> UInt32
public typealias DisposeItem = @convention(c) (UnsafeMutableRawPointer?, UnsafeRawPointer?) -> Void
public typealias WalkItems = @convention(c) (UnsafeMutableRawPointer?, UnsafeRawPointer?, UInt16, UInt16, UInt32, Int32, UnsafeMutableRawPointer?) -> Int16

private struct Tree {
    let items: BalancedTree
    let context: UnsafeMutableRawPointer?
}

/// The trees by their addresses. A tree's address is a block of the size that AVLTree.h gives it, with its signature at the start.
private let trees = Locked([UInt: Tree]())
private let signature: UInt32 = 0x74726565, blockSize = 36

private func tree(_ pointer: UnsafeMutableRawPointer?) -> Tree? { trees.with { $0[UInt(bitPattern: pointer)] } }

private func give(_ item: UnsafeRawBufferPointer, _ data: UnsafeMutableRawPointer?, _ size: UnsafeMutablePointer<UInt32>?) {
    if let start = item.baseAddress { data?.copyMemory(from: start, byteCount: item.count) }
    size?.pointee = UInt32(item.count)
}

/// Makes a tree. The functions put two items in order, tell an item's size, and, if there is one, let go of what an item holds.
@c(AVLInit)
public func avlInit(_ flags: UInt32, _ compare: CompareItems?, _ size: ItemSize?, _ dispose: DisposeItem?, _ context: UnsafeMutableRawPointer?, _ result: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int16 {
    guard let result else { return MemoryStatus.parameter }
    result.pointee = nil
    guard flags == 0, let compare, let size else { return MemoryStatus.parameter }
    let block = UnsafeMutableRawPointer.allocate(byteCount: blockSize, alignment: 4)
    block.initializeMemory(as: UInt8.self, repeating: 0, count: blockSize)
    block.storeBytes(of: signature, as: UInt32.self)
    let items = BalancedTree(order: { compare(block, $0, $1, $2.rawValue) }, size: { Int(size(block, $0)) }, dispose: { dispose?(block, $0) })
    trees.with { $0[UInt(bitPattern: block)] = Tree(items: items, context: context) }
    result.pointee = block
    return 0
}

/// Lets go of a tree's items, from the first (0) or the last (1), and of the tree.
@c(AVLDispose)
public func avlDispose(_ pointer: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ order: UInt16) -> Int16 {
    guard let pointer, let found = tree(pointer.pointee) else { return TreeStatus.invalidTree }
    let status = found.items.removeAll(backward: order == 1)
    guard status == 0 else { return status }
    trees.with { $0[UInt(bitPattern: pointer.pointee)] = nil }
    pointer.pointee!.deallocate()
    pointer.pointee = nil
    return 0
}

/// Calls a function three times for each item, until it doesn't return 0. That result is then the call's.
@c(AVLWalk)
public func avlWalk(_ pointer: UnsafeMutableRawPointer?, _ walk: WalkItems?, _ order: UInt16, _ context: UnsafeMutableRawPointer?) -> Int16 {
    guard let found = tree(pointer) else { return TreeStatus.invalidTree }
    guard let walk else { return MemoryStatus.parameter }
    return found.items.walk(backward: order == 1) { walk(pointer, $0.item, $0.stage.rawValue, $0.kind.rawValue, UInt32($0.level), Int32($0.balance), context) }
}

/// How many items a tree has.
@c(AVLCount)
public func avlCount(_ pointer: UnsafeMutableRawPointer?, _ count: UnsafeMutablePointer<UInt32>?) -> Int16 {
    guard let found = tree(pointer) else { return TreeStatus.invalidTree }
    count?.pointee = UInt32(found.items.count)
    return 0
}

/// The item at a place, from 1, and its size.
@c(AVLGetIndItem)
public func avlGetIndItem(_ pointer: UnsafeMutableRawPointer?, _ index: UInt32, _ data: UnsafeMutableRawPointer?, _ size: UnsafeMutablePointer<UInt32>?) -> Int16 {
    guard let found = tree(pointer) else { return TreeStatus.invalidTree }
    guard let item = found.items.item(at: Int(clamping: index)) else { return TreeStatus.notFound }
    give(item, data, size)
    return 0
}

/// Adds a copy of an item.
@c(AVLInsert)
public func avlInsert(_ pointer: UnsafeMutableRawPointer?, _ data: UnsafeRawPointer?) -> Int16 {
    guard let found = tree(pointer) else { return TreeStatus.invalidTree }
    guard let data else { return MemoryStatus.parameter }
    return found.items.insert(data)
}

/// Takes out the item that is the same as another one, and gives it and its size.
@c(AVLRemove)
public func avlRemove(_ pointer: UnsafeMutableRawPointer?, _ key: UnsafeRawPointer?, _ data: UnsafeMutableRawPointer?, _ size: UnsafeMutablePointer<UInt32>?) -> Int16 {
    guard let found = tree(pointer) else { return TreeStatus.invalidTree }
    guard let key else { return MemoryStatus.parameter }
    return found.items.remove(key) { give($0, data, size) }
}

/// The item that is the same as another one, and its size.
@c(AVLFind)
public func avlFind(_ pointer: UnsafeMutableRawPointer?, _ key: UnsafeRawPointer?, _ data: UnsafeMutableRawPointer?, _ size: UnsafeMutablePointer<UInt32>?) -> Int16 {
    guard let found = tree(pointer) else { return TreeStatus.invalidTree }
    guard let key else { return MemoryStatus.parameter }
    guard let item = found.items.find(key) else { return TreeStatus.notFound }
    give(item, data, size)
    return 0
}

/// The pointer a program keeps with a tree.
@c(AVLGetRefcon)
public func avlGetRefcon(_ pointer: UnsafeMutableRawPointer?, _ context: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int16 {
    let found = tree(pointer)
    context?.pointee = found?.context
    return found == nil ? TreeStatus.invalidTree : 0
}

// MARK: - The functions' pointers, which are the functions themselves

/// The pointer for a function that puts items in order.
@c(NewAVLCompareItemsUPP)
public func newAVLCompareItems(_ routine: UnsafeRawPointer?) -> UnsafeRawPointer? { routine }
/// The pointer for a function that tells an item's size.
@c(NewAVLItemSizeUPP)
public func newAVLItemSize(_ routine: UnsafeRawPointer?) -> UnsafeRawPointer? { routine }
/// The pointer for a function that lets go of what an item holds.
@c(NewAVLDisposeItemUPP)
public func newAVLDisposeItem(_ routine: UnsafeRawPointer?) -> UnsafeRawPointer? { routine }
/// The pointer for a function that a walk calls.
@c(NewAVLWalkUPP)
public func newAVLWalk(_ routine: UnsafeRawPointer?) -> UnsafeRawPointer? { routine }

/// Lets go of the pointer for a function that puts items in order, which keeps nothing.
@c(DisposeAVLCompareItemsUPP)
public func disposeAVLCompareItems(_ pointer: UnsafeRawPointer?) {}
/// Lets go of the pointer for a function that tells an item's size, which keeps nothing.
@c(DisposeAVLItemSizeUPP)
public func disposeAVLItemSize(_ pointer: UnsafeRawPointer?) {}
/// Lets go of the pointer for a function that lets go of what an item holds, which keeps nothing.
@c(DisposeAVLDisposeItemUPP)
public func disposeAVLDisposeItem(_ pointer: UnsafeRawPointer?) {}
/// Lets go of the pointer for a function that a walk calls, which keeps nothing.
@c(DisposeAVLWalkUPP)
public func disposeAVLWalk(_ pointer: UnsafeRawPointer?) {}

/// Calls a function that puts items in order.
@c(InvokeAVLCompareItemsUPP)
public func invokeAVLCompareItems(_ tree: UnsafeMutableRawPointer?, _ first: UnsafeRawPointer?, _ second: UnsafeRawPointer?, _ kind: UInt16, _ routine: CompareItems?) -> Int32 {
    routine?(tree, first, second, kind) ?? 0
}
/// Calls a function that tells an item's size.
@c(InvokeAVLItemSizeUPP)
public func invokeAVLItemSize(_ tree: UnsafeMutableRawPointer?, _ item: UnsafeRawPointer?, _ routine: ItemSize?) -> UInt32 { routine?(tree, item) ?? 0 }
/// Calls a function that lets go of what an item holds.
@c(InvokeAVLDisposeItemUPP)
public func invokeAVLDisposeItem(_ tree: UnsafeMutableRawPointer?, _ item: UnsafeRawPointer?, _ routine: DisposeItem?) { routine?(tree, item) }
/// Calls a function that a walk calls.
@c(InvokeAVLWalkUPP)
public func invokeAVLWalk(_ tree: UnsafeMutableRawPointer?, _ item: UnsafeRawPointer?, _ stage: UInt16, _ kind: UInt16, _ level: UInt32, _ balance: Int32, _ context: UnsafeMutableRawPointer?,
                          _ routine: WalkItems?) -> Int16 { routine?(tree, item, stage, kind, level, balance, context) ?? 0 }
#endif
