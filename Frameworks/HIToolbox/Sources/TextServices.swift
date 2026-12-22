// HIToolbox is a macOS framework; the C interface also builds where there is no SDK.
#if os(macOS) || !canImport(Darwin)
import Foundation
import CoreFoundation
import GraphiteCore
import HIToolboxPrivate

/// The active Text Services Manager document. A 64-bit program has no
/// documents of its own here, so there is none.
@c(TSMGetActiveDocument)
public func activeTextServicesDocument() -> OpaquePointer? { nil }

/// Copies a property of the application's default document (a NULL
/// document). Writes at most `bufferSize` bytes and reports the full size.
@c(TSMGetDocumentProperty)
public func textServicesDocumentProperty(_ document: OpaquePointer?, _ tag: UInt32, _ bufferSize: UInt32,
                                         _ actualSize: UnsafeMutablePointer<UInt32>?, _ buffer: UnsafeMutableRawPointer?) -> Int32 {
    guard document == nil, actualSize != nil || buffer != nil else { return TextServicesError.parameter.status }
    do throws(TextServicesError) {
        if FourCharCode(rawValue: tag) == TextServicesDocuments.inputModeTag {
            try TextServicesDocuments.checkInputModeRead(bufferSize: Int(bufferSize))
            return 0
        }
        let bytes = try TextServicesDocuments.property(FourCharCode(rawValue: tag))
        actualSize?.pointee = UInt32(bytes.count)
        let count = min(Int(bufferSize), bytes.count)
        if let buffer, count > 0 {
            bytes.withUnsafeBytes { buffer.copyMemory(from: $0.baseAddress!, byteCount: count) }
        }
        return 0
    } catch {
        return error.status
    }
}

/// Stores a property on the application's default document (a NULL document).
@c(TSMSetDocumentProperty)
public func setTextServicesDocumentProperty(_ document: OpaquePointer?, _ tag: UInt32, _ size: UInt32,
                                            _ data: UnsafeMutableRawPointer?) -> Int32 {
    guard document == nil, let data else { return TextServicesError.parameter.status }
    let bytes = [UInt8](UnsafeRawBufferPointer(start: data, count: Int(size)))
    do throws(TextServicesError) {
        try TextServicesDocuments.setProperty(FourCharCode(rawValue: tag), bytes: bytes)
        return 0
    } catch {
        return error.status
    }
}

/// Removes a property from the application's default document (a NULL document).
@c(TSMRemoveDocumentProperty)
public func removeTextServicesDocumentProperty(_ document: OpaquePointer?, _ tag: UInt32) -> Int32 {
    guard document == nil else { return TextServicesError.parameter.status }
    do throws(TextServicesError) {
        try TextServicesDocuments.removeProperty(FourCharCode(rawValue: tag))
        return 0
    } catch {
        return error.status
    }
}

/// The Mac encoding of the application's resources: that of the localization
/// the main bundle runs in, else its development region, else the system's
/// language.
@c(GetApplicationTextEncoding)
public func applicationTextEncoding() -> UInt32 {
    ApplicationTextEncoding.encoding(forLanguage: applicationLanguage())
}

private func applicationLanguage() -> String? {
    if let bundle = CFBundleGetMainBundle() {
        if let localizations = CFBundleCopyBundleLocalizations(bundle),
           let preferred = CFBundleCopyPreferredLocalizationsFromArray(localizations),
           CFArrayGetCount(preferred) > 0,
           let first = swiftString(CFArrayGetValueAtIndex(preferred, 0)),
           CFArrayGetCount(localizations) > 0 {
            return first
        }
        if let region = CFBundleGetDevelopmentRegion(bundle) {
            return swiftString(UnsafeRawPointer(Unmanaged.passUnretained(region).toOpaque()))
        }
    }
    let key = makeCFString("AppleLanguages")
    guard let value = CFPreferencesCopyValue(key, kCFPreferencesAnyApplication, kCFPreferencesCurrentUser, kCFPreferencesAnyHost) else {
        return nil
    }
    let object = value as AnyObject
    guard CFGetTypeID(object) == CFArrayGetTypeID() else { return nil }
    let languages = unsafeBitCast(object, to: CFArray.self)
    guard CFArrayGetCount(languages) > 0 else { return nil }
    return swiftString(CFArrayGetValueAtIndex(languages, 0))
}
#endif
