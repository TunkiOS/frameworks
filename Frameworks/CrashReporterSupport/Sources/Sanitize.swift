import CoreFoundation
import CrashReporterSupportPrivate
import Foundation

// What the options change was seen for too few paths to tell, so they change nothing here.
@_cdecl("CRCopySanitizedPath")
public func copySanitizedPath(_ path: Unmanaged<CFString>?, _ options: CFOptionFlags) -> Unmanaged<CFString>? {
    guard let path else { return nil }
    return .passRetained(sanitizedPath(path.takeUnretainedValue() as String) as CFString)
}
