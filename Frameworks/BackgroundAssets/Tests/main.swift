import BackgroundAssets
import Foundation

// Downloads of local files, against a build of this framework.

func check(_ condition: Bool, _ what: String, line: UInt = #line) { precondition(condition, "\(what) (line \(line))") }
func wait(_ what: String, line: UInt = #line, until condition: () -> Bool) {
    let end = Date(timeIntervalSinceNow: 20)
    while !condition(), end.timeIntervalSinceNow > 0 { RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.01)) }
    check(condition(), what, line: line)
}

let folder = FileManager.default.temporaryDirectory.appendingPathComponent("BackgroundAssetsTests-\(getpid())")
try! FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
let source = folder.appendingPathComponent("source")
try! Data("some assets".utf8).write(to: source)

func download(_ name: String, _ url: URL = source, essential: Bool = false, priority: BADownload.Priority = .default) -> BAURLDownload {
    BAURLDownload(identifier: name, request: URLRequest(url: url), essential: essential, fileSize: 11, applicationGroupIdentifier: "group.a", priority: priority)
}

final class Delegate: NSObject, BADownloadManagerDelegate, @unchecked Sendable {
    private let lock = NSLock()
    private var entries: [String] = [], file: URL?
    var log: [String] { lock.withLock { entries } }
    var last: URL? { lock.withLock { file } }
    func downloadDidBegin(_ download: BADownload) { lock.withLock { entries.append("begin \(download.identifier)") } }
    func download(_ download: BADownload, failedWithError error: Error) { lock.withLock { entries.append("fail \(download.identifier)") } }
    func download(_ download: BADownload, finishedWithFileURL fileURL: URL) {
        lock.withLock {
            entries.append("finish \(download.identifier)")
            file = fileURL
        }
    }
}

func code(_ body: () throws -> Void) -> Int? {
    do { try body() } catch { return (error as NSError).code }
    return nil
}

func values() {
    let essential = download("a", essential: true, priority: BADownload.Priority(rawValue: 5000))
    check(essential.identifier == "a" && essential.isEssential && essential.priority == .max && essential.state == .created, "a download")
    let other = essential.removingEssential()
    check(!other.isEssential && other.uniqueIdentifier == essential.uniqueIdentifier && other == essential && other != download("a"), "a copy")
    let data = try! NSKeyedArchiver.archivedData(withRootObject: essential, requiringSecureCoding: true)
    let read = try! NSKeyedUnarchiver.unarchivedObject(ofClass: BAURLDownload.self, from: data)!
    check(read == essential && read.isEssential && read.priority == .max && read.identifier == "a", "an archived one")
}

func downloads() {
    let manager = BADownloadManager.shared, delegate = Delegate()
    manager.delegate = delegate
    check(code { try manager.scheduleDownload(download("e", essential: true)) } == 109, "an essential one")
    let one = download("one")
    check(code { try manager.scheduleDownload(one) } == nil, "a download")
    wait("it finished") { delegate.log == ["begin one", "finish one"] }
    check(one.state == .finished && (try! String(contentsOf: delegate.last!, encoding: .utf8)) == "some assets", "its file")
    try! FileManager.default.removeItem(at: delegate.last!)
    check(code { try manager.cancel(one) } == 101, "it is no longer there")

    let missing = download("missing", folder.appendingPathComponent("none"))
    check(code { try manager.startForegroundDownload(missing) } == nil, "no such file")
    wait("it failed") { delegate.log.last == "fail missing" }
    check(missing.state == .failed && (try! manager.fetchCurrentDownloads()).isEmpty, "no downloads")

    var control: Bool?, late: Bool?
    manager.withExclusiveControl({ acquired, _ in DispatchQueue.main.async { control = acquired } })
    manager.withExclusiveControl(beforeDate: .distantPast) { acquired, _ in DispatchQueue.main.async { late = acquired } }
    wait("control") { control == true && late == false }
}

@available(macOS 26.4, iOS 26.4, macCatalyst 26.4, *)
func packs() {
    let manager = __BAAssetPackManager.shared
    var found: Int?, count: Int?
    manager.getAssetPack(withIdentifier: "a") { _, error in
        let code = (error as NSError?)?.code
        DispatchQueue.main.async { found = code }
    }
    manager.getAllAssetPacks { all, _ in
        let packs = all?.count
        DispatchQueue.main.async { count = packs }
    }
    wait("no asset packs") { found == 0 && count == 0 }
    check(!manager.assetPackIsAvailableLocally(withID: "a"), "nothing is here")
    check(code { _ = try manager.url(forPath: "x") } == 1, "no file")
    check(code { _ = try __BAAssetPackManifest(contentsOf: folder.appendingPathComponent("none"), appGroupID: "group.a") } == NSFileReadNoSuchFileError, "no manifest")
}

values()
downloads()
if #available(macOS 26.4, iOS 26.4, macCatalyst 26.4, *) { packs() }
try? FileManager.default.removeItem(at: folder)
print("BackgroundAssets tests passed")
