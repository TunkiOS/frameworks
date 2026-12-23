import BackgroundAssetsPrivate
import Foundation

// The functions of Bridge.h, in Foundation's types.

private final class Downloads: NSObject {
    var list = DownloadList()
}
private func downloads(_ value: AnyObject) -> Downloads { value as! Downloads }

@_cdecl("BANewDownloads")
func newDownloads() -> Unmanaged<AnyObject> { .passRetained(Downloads()) }

@_cdecl("BASchedule")
func schedule(_ value: AnyObject, _ identifier: NSString, _ priority: Int, _ isEssential: Bool) -> Int {
    downloads(value).list.schedule(identifier as String, priority: priority, isEssential: isEssential)?.rawValue ?? 0
}

@_cdecl("BAStartForeground")
func startForeground(_ value: AnyObject, _ identifier: NSString, _ priority: Int, _ isEssential: Bool) -> Int {
    downloads(value).list.startForeground(identifier as String, priority: priority, isEssential: isEssential)?.rawValue ?? 0
}

@_cdecl("BARemove")
func remove(_ value: AnyObject, _ identifier: NSString) -> Int { downloads(value).list.remove(identifier as String)?.rawValue ?? 0 }

@_cdecl("BANext")
func next(_ value: AnyObject) -> Unmanaged<AnyObject>? { downloads(value).list.next().map { .passRetained($0 as NSString) } }

@_cdecl("BAIdentifiers")
func identifiers(_ value: AnyObject) -> Unmanaged<AnyObject> { .passRetained(downloads(value).list.identifiers as NSArray) }
