import CoreMedia
import CoreMediaPrivate
import CoreVideo
import Foundation

/// What values are attached to: an object of Core Media's, or a picture, which Core Video keeps the values of. Nothing else can have any.
private enum Bearer {
    case media(MediaBearer)
    case picture(CVBuffer)

    init?(_ reference: CMAttachmentBearer) {
        if let bearer = object(reference, as: MediaBearer.self) {
            self = .media(bearer)
        } else if !isMissing(reference), [CVPixelBufferGetTypeID(), CVMetalTextureGetTypeID()].contains(CFGetTypeID(reference)) {
            self = .picture(unsafeBitCast(reference, to: CVBuffer.self))
        } else {
            return nil
        }
    }

    func set(_ value: AnyObject?, for key: String, mode: UInt32) {
        switch self {
        case .media(let bearer): bearer.attachments.set(value, for: key, mode: Int(mode))
        case .picture(let buffer):
            guard let value else { return CVBufferRemoveAttachment(buffer, key as CFString) }
            if let mode = CVAttachmentMode(rawValue: mode) { CVBufferSetAttachment(buffer, key as CFString, value, mode) }
        }
    }

    func values(mode: UInt32) -> [String: AnyObject]? {
        switch self {
        case .media(let bearer): return bearer.attachments.values(mode: Int(mode))
        case .picture(let buffer):
            return CVAttachmentMode(rawValue: mode).flatMap { CVBufferCopyAttachments(buffer, $0) as? [String: AnyObject] }
        }
    }

    func removeAll() {
        switch self {
        case .media(let bearer): bearer.attachments.removeAll()
        case .picture(let buffer): CVBufferRemoveAllAttachments(buffer)
        }
    }
}

@_cdecl("CMSetAttachment") @implementation
public func CMSetAttachment(_ target: CMAttachmentBearer, _ key: CFString, _ value: CFTypeRef?, _ attachmentMode: CMAttachmentMode) {
    Bearer(target)?.set(value, for: key as String, mode: attachmentMode)
}

@_cdecl("CMGetAttachment") @implementation
public func CMGetAttachment(_ target: CMAttachmentBearer, _ key: CFString,
                            _ attachmentModeOut: UnsafeMutablePointer<CMAttachmentMode>?) -> Unmanaged<CFTypeRef>? {
    guard let bearer = Bearer(target) else { return nil }
    let name = key as String
    if case .media(let object) = bearer {
        guard let found = object.attachments.value(for: name) else { return nil }
        attachmentModeOut?.pointee = CMAttachmentMode(found.mode)
        return .passUnretained(found.value)
    }
    for mode in [CMAttachmentMode(0), 1] {
        guard let value = bearer.values(mode: mode)?[name] else { continue }
        attachmentModeOut?.pointee = mode
        return .passUnretained(value)
    }
    return nil
}

@_cdecl("CMRemoveAttachment") @implementation
public func CMRemoveAttachment(_ target: CMAttachmentBearer, _ key: CFString) { Bearer(target)?.set(nil, for: key as String, mode: 0) }

@_cdecl("CMRemoveAllAttachments") @implementation
public func CMRemoveAllAttachments(_ target: CMAttachmentBearer) { Bearer(target)?.removeAll() }

// An object that Swift returns as it is would be autoreleased, and the caller owns this one.
@_cdecl("CMCopyDictionaryOfAttachments")
public func copyAttachments(_ allocator: CFAllocator?, _ target: CMAttachmentBearer, _ attachmentMode: CMAttachmentMode) -> Unmanaged<CFDictionary>? {
    // QUIRK: without any, a picture has an empty dictionary and the others have none. Observed on macOS 27.0; Tests/main.m pins it.
    Bearer(target)?.values(mode: attachmentMode).map { copied($0) }
}

@_cdecl("CMSetAttachments") @implementation
public func CMSetAttachments(_ target: CMAttachmentBearer, _ theAttachments: CFDictionary, _ attachmentMode: CMAttachmentMode) {
    guard let bearer = Bearer(target), let values = object(theAttachments, as: NSDictionary.self) else { return }
    for (key, value) in values { if let key = key as? String { bearer.set(value as AnyObject, for: key, mode: attachmentMode) } }
}

@_cdecl("CMPropagateAttachments") @implementation
public func CMPropagateAttachments(_ source: CMAttachmentBearer, _ destination: CMAttachmentBearer) {
    guard let source = Bearer(source), let destination = Bearer(destination) else { return }
    for (key, value) in source.values(mode: kCMAttachmentMode_ShouldPropagate) ?? [:] {
        destination.set(value, for: key, mode: kCMAttachmentMode_ShouldPropagate)
    }
}
