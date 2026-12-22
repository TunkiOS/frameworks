import CoreMedia
import Foundation
import VideoToolboxPrivate

/// The object behind a `VTMultiPassStorageRef`.
final class MultiPassStorage: ReferenceObject {
    override class var typeID: CFTypeID { 0x5654_0006 }

    let statistics: PassStatistics

    init(statistics: PassStatistics) { self.statistics = statistics }
}

/// Claims the file a URL names; none for NULL.
func fileClaim(_ url: UnsafeRawPointer?, keepsFile: Bool = false) throws(Status) -> FileClaim? {
    guard let url else { return nil }
    guard let url = cfValue(url) as? URL, url.isFileURL else { throw .parameter }
    return try FileClaim(path: url.path, keepsFile: keepsFile)
}

/// The type of multi-pass storage.
@c(VTMultiPassStorageGetTypeID)
public func multiPassStorageGetTypeID() -> UInt { MultiPassStorage.typeID }

/// Creates storage for what a session's passes learn, for the caller to release. A file is made
/// at the URL, where there must be none, and removed unless the options say to keep it.
@c(VTMultiPassStorageCreate)
public func multiPassStorageCreate(
    _ allocator: UnsafeRawPointer?, _ url: UnsafeRawPointer?, _ range: CMTimeRange, _ options: UnsafeRawPointer?,
    _ out: UnsafeMutablePointer<UnsafeRawPointer?>?
) -> OSStatus {
    status { () throws(Status) in
        guard let out else { throw .parameter }
        let options = cfValue(options) as? [String: Any]
        let keepsFile = (options?[kVTMultiPassStorageCreationOption_DoNotDelete as String] as? NSNumber)?.boolValue == true
        out.pointee = retained(MultiPassStorage(statistics: PassStatistics(claim: try fileClaim(url, keepsFile: keepsFile))))
    }
}

/// Ends the storage's use, and removes its file; an error the second time.
@c(VTMultiPassStorageClose)
public func multiPassStorageClose(_ reference: UnsafeRawPointer?) -> OSStatus {
    status { () throws(Status) in
        guard let storage = object(reference, as: MultiPassStorage.self) else { throw .parameter }
        try storage.statistics.close()
    }
}
