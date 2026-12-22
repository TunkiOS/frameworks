import Foundation
import iPod

func check(_ condition: Bool, _ name: String, line: Int = #line) {
    precondition(condition, "\(name), line \(line)")
}

check(iPodGetTypeID() != 0 && iPodGetTypeID() != iPodPreferenceGetTypeID(), "types")

let callback: iPodCallback = { _, _, _, _ in }
check(iPodRegisterWithServer(nil, nil, nil, nil) == -25171, "registering")
check(iPodRegisterWithServer(CFRunLoopGetMain(), CFRunLoopMode.defaultMode.rawValue, callback, nil) == 0 && iPodUnregisterFromServer() == 0, "registering")

check(iPodCopyConnected(nil) == -25171, "missing arguments")
check(iPodCopyName(nil, nil) == -25171 && iPodCopyMountpoint(nil, nil) == -25171 && iPodCopyRevision(nil, nil) == -25171, "missing arguments")
check(iPodCopyPreferences(nil, nil) == -25171 && iPodSetPreferences(nil, nil) == -25171, "missing arguments")
check(iPodAquireLock(nil) == -25171 && iPodReleaseLock(nil) == -25171 && iPodGetUniqueID(nil) == 0, "missing arguments")
var value: UInt8 = 5
iPodPreferenceGetValue(nil, 1, &value)
iPodPreferenceSetValue(nil, 1, &value)
check(value == 5, "missing arguments")

var connected: CFArray?
let status = iPodCopyConnected(&connected)
if status == 0 {
    // The machine has one.
    for object in connected! as [AnyObject] {
        let pod = unsafeBitCast(object, to: iPod.self)
        var name: CFString?, url: CFURL?, revision: CFString?, preferences: iPodPreference?
        check(CFGetTypeID(object) == iPodGetTypeID() && iPodGetUniqueID(pod) != 0, "iPods")
        check(iPodCopyName(pod, &name) == 0 && iPodCopyMountpoint(pod, &url) == 0 && iPodCopyRevision(pod, &revision) == 0, "iPods")
        check(name != nil && url != nil && revision != nil && iPodAquireLock(pod) == 0 && iPodReleaseLock(pod) == 0, "iPods")
        check(iPodCopyPreferences(pod, &preferences) == 0 && preferences != nil, "iPods")
    }
} else {
    check(status == -25170 && connected == nil, "no iPod")
}
