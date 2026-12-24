import Foundation
import ImageIO
import MediaAccessibilityPrivate

// The caption of a picture file, read and written through ImageIO as a tag of the file's XMP metadata.

private func failure(_ reason: ImageCaption.Failure) -> Unmanaged<CFError> {
    let error = NSError(domain: ImageCaption.errorDomain, code: reason.code, userInfo: [ImageCaption.descriptionKey: reason.description])
    return Unmanaged.passRetained(error as CFError)
}

/// The path of the metadata tag a picture's caption is kept in.
@_cdecl("MAImageCaptioningCopyMetadataTagPath")
public func captionTagPath() -> Unmanaged<CFString> {
    Unmanaged.passRetained(ImageCaption.tagPath as CFString)
}

/// The caption of the picture at an address, or nil if it has none. An address nothing can be read at is an error; a
/// file that is no picture just has no caption.
@_cdecl("MAImageCaptioningCopyCaption")
public func caption(_ url: NSURL, _ error: UnsafeMutablePointer<Unmanaged<CFError>?>?) -> Unmanaged<CFString>? {
    guard (try? (url as URL).checkResourceIsReachable()) == true, let source = CGImageSourceCreateWithURL(url as CFURL, nil) else {
        error?.pointee = failure(.unreadable(address: (url as URL).absoluteString))
        return nil
    }
    guard let metadata = CGImageSourceCopyMetadataAtIndex(source, 0, nil) else { return nil }
    return CGImageMetadataCopyStringValueWithPath(metadata, nil, ImageCaption.tagPath as CFString).map(Unmanaged.passRetained)
}

/// Writes the picture file again with a caption, or without one when `string` is nil. The pixels stay as they are.
@_cdecl("MAImageCaptioningSetCaption")
public func setCaption(_ url: NSURL, _ string: NSString?, _ error: UnsafeMutablePointer<Unmanaged<CFError>?>?) -> Bool {
    guard (try? (url as URL).checkResourceIsReachable()) == true, let source = CGImageSourceCreateWithURL(url as CFURL, nil) else {
        error?.pointee = failure(.unreadable(address: (url as URL).absoluteString))
        return false
    }
    let path = ImageCaption.tagPath as CFString
    let metadata = CGImageSourceCopyMetadataAtIndex(source, 0, nil).flatMap(CGImageMetadataCreateMutableCopy) ?? CGImageMetadataCreateMutable()
    if let string {
        _ = CGImageMetadataSetValueWithPath(metadata, nil, path, string as CFString)
    } else {
        _ = CGImageMetadataRemoveTagWithPath(metadata, nil, path)
    }
    let written = NSMutableData()
    guard let type = CGImageSourceGetType(source),
          let destination = CGImageDestinationCreateWithData(written, type, CGImageSourceGetCount(source), nil),
          CGImageDestinationCopyImageSource(destination, source, [kCGImageDestinationMetadata: metadata] as CFDictionary, nil),
          written.write(to: url as URL, atomically: true)
    else {
        error?.pointee = failure(.unwritable)
        return false
    }
    return true
}
