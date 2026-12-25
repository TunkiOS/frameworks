//
//  ControlPictures32.swift
//  HIToolbox
//
//  The pictures image wells and picture controls show, read from the
//  handles and resources their content names.
//

#if !canImport(Darwin) && !_pointerBitWidth(_64)

import GraphiteCore
import Graphite2D
import GraphiteControls
import HIToolboxPrivate
import HIToolboxHeaders

/// The address of the handle a picture source names: the handle itself, or
/// the 'PICT' resource of that ID in an open file, 0 if there is none.
func pictureHandle(_ source: ControlContent.PictureSource) -> UInt {
    switch source {
    case .handle(let address): return address
    case .resource(let id): return UInt(bitPattern: HIToolboxHeaders.GetResource(0x5049_4354, id))
    }
}

/// Reads the picture an image well's content or a picture control's handle
/// names into the control. The handle's bytes are read now: a picture the
/// program changes afterwards is shown once it is set again.
func loadPicture(of found: ControlModel) {
    let address: UInt
    switch found.control.kind {
    case .imageWell, .bevelButton:
        let content = found.settings[ControlDataTag.content].flatMap { ControlContent(bytes: $0) }
        address = content?.picture.map(pictureHandle) ?? 0
    case .picture:
        let bytes = found.settings[ControlDataTag.pictureHandle] ?? []
        address = bytes.count == MemoryLayout<UInt>.size ? bytes.withUnsafeBytes { $0.loadUnaligned(as: UInt.self) } : 0
    default:
        return
    }
    guard let handle = Handle(bitPattern: address), let block = handle.pointee else {
        found.control.picture = nil
        return
    }
    let size = max(Int(HIToolboxHeaders.GetHandleSize(handle)), 0)
    found.control.picture = try? Graphite2D.Picture(bytes: UnsafeRawBufferPointer(start: UnsafeRawPointer(block), count: size))
}

#endif
