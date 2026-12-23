import Foundation
import ImageCaptureCorePrivate

// The functions of Bridge.h: the private module's models, in Foundation's types.

private typealias Connection = CameraConnection<VolumeLibrary>

/// Holds a model for the Objective-C classes.
private final class Box<Model>: NSObject, @unchecked Sendable {
    let model: Model
    init(_ model: Model) { self.model = model }
}

/// Carries a block or an object to another queue.
private struct Carried<Value>: @unchecked Sendable { let value: Value }

private func connection(_ box: AnyObject) -> Connection { (box as! Box<Connection>).model }
private func entry(_ box: AnyObject) -> CameraEntry { (box as! Box<CameraEntry>).model }

/// The queue that waits for cameras.
private let work = DispatchQueue(label: "ImageCaptureCore.cameras")
@Sendable private func onWork(_ body: @escaping () -> Void) {
    let body = Carried(value: body)
    work.async { body.value() }
}
@Sendable private func onMain(_ body: @escaping () -> Void) {
    let body = Carried(value: body)
    DispatchQueue.main.async { body.value() }
}

// MARK: The cameras attached

/// Looks for cameras each second. Only `work` uses it.
private final class Watcher: @unchecked Sendable {
    static let shared = Watcher()
    private let library = VolumeLibrary()
    private var list = CameraList()
    private var timer: DispatchSourceTimer?

    func start(_ changed: @escaping (NSArray, NSArray) -> Void) {
        timer?.cancel()
        let timer = DispatchSource.makeTimerSource(queue: work)
        let changed = Carried(value: changed)
        var isFirst = true
        timer.setEventHandler { [self] in
            let change = list.update(library.cameras())
            guard isFirst || !change.isEmpty else { return }
            isFirst = false
            let lists = Carried(value: (change.added.map(values) as NSArray, change.removed.map(\.key) as NSArray))
            onMain { changed.value(lists.value.0, lists.value.1) }
        }
        timer.schedule(deadline: .now(), repeating: 1, leeway: .milliseconds(100))
        timer.resume()
        self.timer = timer
    }

    func stop() {
        timer?.cancel()
        timer = nil
    }

    private func values(_ camera: Camera) -> [String: Any] {
        var values: [String: Any] = ["key": camera.key, "name": camera.model, "identifier": camera.identifier, "vendor": camera.vendor,
                                     "product": camera.product, "location": camera.usbLocation, "canDelete": camera.canDelete, "isPTP": camera.isPTP,
                                     "connection": Box(Connection(camera: camera, library: library, work: onWork, main: onMain))]
        values["mountPoint"] = camera.mountPoint
        return values
    }
}

@_cdecl("ICWatchCameras")
func watchCameras(_ changed: @escaping @convention(block) (NSArray, NSArray) -> Void) { onWork { Watcher.shared.start { changed($0, $1) } } }

@_cdecl("ICStopWatchingCameras")
func stopWatchingCameras() { onWork { Watcher.shared.stop() } }

// MARK: Connections

@_cdecl("ICConnectionIsOpen")
func connectionIsOpen(_ box: AnyObject) -> Bool { connection(box).isOpen }

@_cdecl("ICConnectionOpen")
func connectionOpen(_ box: AnyObject, _ done: @escaping @convention(block) (Int) -> Void, _ cataloged: @escaping @convention(block) (NSArray) -> Void) {
    connection(box).open(done: { done($0?.rawValue ?? 0) }, cataloged: { catalog in
        cataloged(catalog.items.map { item in
            var values: [String: Any] = ["entry": Box(item.entry), "name": item.entry.name, "type": item.type, "isFolder": item.entry.isFolder,
                                         "isMedia": item.isMedia, "isRaw": FileTypes.isRaw(item.type), "size": item.entry.size,
                                         "folder": item.entry.folder, "date": Date(timeIntervalSince1970: TimeInterval(item.entry.modified))]
            values["parent"] = item.parent
            return values
        } as NSArray)
    })
}

@_cdecl("ICConnectionClose")
func connectionClose(_ box: AnyObject, _ done: @escaping @convention(block) (Int) -> Void) { connection(box).close { done($0?.rawValue ?? 0) } }

@_cdecl("ICConnectionEject")
func connectionEject(_ box: AnyObject, _ closed: @escaping @convention(block) () -> Void, _ done: @escaping @convention(block) (Int) -> Void) {
    connection(box).eject(closed: { closed() }, done: { done($0?.rawValue ?? 0) })
}

@_cdecl("ICConnectionDetach")
func connectionDetach(_ box: AnyObject) { connection(box).detach() }

@_cdecl("ICConnectionDownload")
func connectionDownload(_ box: AnyObject, _ item: AnyObject, _ folder: NSString, _ name: NSString?, _ overwrites: Bool,
                        _ done: @escaping @convention(block) (NSString?, Int) -> Void) {
    connection(box).download(entry(item), to: folder as String, as: name as String?, overwrites: overwrites) { done($0 as NSString?, $1?.rawValue ?? 0) }
}

@_cdecl("ICConnectionRead")
func connectionRead(_ box: AnyObject, _ item: AnyObject, _ offset: Int64, _ length: Int64, _ done: @escaping @convention(block) (NSData?, Int) -> Void) {
    connection(box).read(entry(item), offset: offset, length: length) { done($0.map { Data($0) as NSData }, $1?.rawValue ?? 0) }
}

@_cdecl("ICConnectionDelete")
func connectionDelete(_ box: AnyObject, _ items: NSArray, _ done: @escaping @convention(block) (NSArray, Int) -> Void) {
    connection(box).delete(items.map { entry($0 as AnyObject) }) { done($0 as NSArray, $1?.rawValue ?? 0) }
}
