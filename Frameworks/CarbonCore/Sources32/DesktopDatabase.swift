// The Desktop Manager in the 32-bit CarbonCore off Apple platforms: thin exports
// over CarbonCorePrivate's DesktopDatabase. Each call has a form that a program
// needn't wait for, which here is done when it returns.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import CarbonCorePrivate

private typealias Call = (FileBlock) -> Int16

private var desktop: DesktopDatabase { DesktopDatabase.shared }

private func now(_ block: UnsafeMutableRawPointer?, _ call: Call) -> Int16 { FileBlock.perform(block, asynchronously: false, call) }

private func later(_ block: UnsafeMutableRawPointer?, _ call: Call) -> Int16 {
    FileBlock.perform(block, asynchronously: true, call) { block, routine in
        guard let address = UnsafeRawPointer(bitPattern: UInt(routine)) else { return }
        unsafeBitCast(address, to: (@convention(c) (UnsafeMutableRawPointer?) -> Void).self)(block)
    }
}

// MARK: The database

/// Opens the volume's desktop database.
@c(PBDTGetPath)
public func pbDTGetPath(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, desktop.open) }

/// The same, and tells whether there was one.
@c(PBDTOpenInform)
public func pbDTOpenInform(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, desktop.openTelling) }

/// Closes it.
@c(PBDTCloseDown)
public func pbDTCloseDown(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, desktop.close) }

/// Writes the database, which has no file here.
@c(PBDTFlushSync)
public func pbDTFlushSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, desktop.flush) }

@c(PBDTFlushAsync)
public func pbDTFlushAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, desktop.flush) }

/// Empties it.
@c(PBDTResetSync)
public func pbDTResetSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, desktop.reset) }

@c(PBDTResetAsync)
public func pbDTResetAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, desktop.reset) }

/// Removes one that is closed.
@c(PBDTDeleteSync)
public func pbDTDeleteSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, desktop.remove) }

@c(PBDTDeleteAsync)
public func pbDTDeleteAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, desktop.remove) }

/// Its size.
@c(PBDTGetInfoSync)
public func pbDTGetInfoSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, desktop.information) }

@c(PBDTGetInfoAsync)
public func pbDTGetInfoAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, desktop.information) }

// MARK: Applications

/// Adds an application of a creator.
@c(PBDTAddAPPLSync)
public func pbDTAddAPPLSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, desktop.addApplication) }

@c(PBDTAddAPPLAsync)
public func pbDTAddAPPLAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, desktop.addApplication) }

/// Finds one.
@c(PBDTGetAPPLSync)
public func pbDTGetAPPLSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, desktop.findApplication) }

@c(PBDTGetAPPLAsync)
public func pbDTGetAPPLAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, desktop.findApplication) }

/// Removes one.
@c(PBDTRemoveAPPLSync)
public func pbDTRemoveAPPLSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, desktop.removeApplication) }

@c(PBDTRemoveAPPLAsync)
public func pbDTRemoveAPPLAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, desktop.removeApplication) }

// MARK: Icons

/// Adds the icon for files of a type and creator.
@c(PBDTAddIconSync)
public func pbDTAddIconSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, desktop.addIcon) }

@c(PBDTAddIconAsync)
public func pbDTAddIconAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, desktop.addIcon) }

/// Finds one.
@c(PBDTGetIconSync)
public func pbDTGetIconSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, desktop.icon) }

@c(PBDTGetIconAsync)
public func pbDTGetIconAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, desktop.icon) }

/// The types and kinds of icons that there are.
@c(PBDTGetIconInfoSync)
public func pbDTGetIconInfoSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, desktop.iconInformation) }

@c(PBDTGetIconInfoAsync)
public func pbDTGetIconInfoAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, desktop.iconInformation) }

// MARK: Comments

/// Sets the comment of a file or a folder.
@c(PBDTSetCommentSync)
public func pbDTSetCommentSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, desktop.setComment) }

@c(PBDTSetCommentAsync)
public func pbDTSetCommentAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, desktop.setComment) }

/// The comment.
@c(PBDTGetCommentSync)
public func pbDTGetCommentSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, desktop.comment) }

@c(PBDTGetCommentAsync)
public func pbDTGetCommentAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, desktop.comment) }

/// Removes it.
@c(PBDTRemoveCommentSync)
public func pbDTRemoveCommentSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, desktop.removeComment) }

@c(PBDTRemoveCommentAsync)
public func pbDTRemoveCommentAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, desktop.removeComment) }
#endif
