import Foundation
import ImageCaptureCorePrivate
import Testing

let camera = Camera(model: "Snap 3", port: "usb:001,004")

@Test func cameras() {
    #expect(camera.usbLocation == 0x0104_0000 && Camera(model: "", port: "disk:/a").usbLocation == 0 && Camera(model: "", port: "usb:").usbLocation == 0)
    #expect(UUID(uuidString: camera.identifier) != nil && camera.identifier == camera.identifier)
    #expect(camera.identifier != Camera(model: "Snap 3", port: "usb:001,005").identifier)
}

@Test func attaching() {
    var list = CameraList()
    let other = Camera(model: "Other", port: "usb:001,005")
    #expect(list.update([camera]).added == [camera] && list.update([camera]).isEmpty)
    let change = list.update([other])
    #expect(change.added == [other] && change.removed == [camera] && list.cameras == [other])
}

@Test func types() {
    #expect(FileTypes.type(name: "A.JPG", mime: "") == "public.jpeg" && FileTypes.type(name: "a", mime: "video/x") == "public.movie")
    #expect(FileTypes.type(name: "a.zzz", mime: "") == "public.data" && FileTypes.isRaw(FileTypes.type(name: "a.CR2", mime: "")))
    #expect(FileTypes.isMedia("public.jpeg") && !FileTypes.isMedia("public.plain-text") && !FileTypes.isMedia("public.data"))
}

let entries = [CameraEntry(folder: "/", name: "DCIM", isFolder: true), CameraEntry(folder: "/DCIM", name: "100", isFolder: true),
               CameraEntry(folder: "/DCIM/100", name: "a.jpg", size: 4), CameraEntry(folder: "/", name: "notes.txt")]

@Test func catalogs() {
    let items = Catalog(entries).items
    #expect(items.map(\.parent) == [nil, 0, 1, nil] && items.map(\.isMedia) == [false, false, true, false])
    #expect(items.map(\.type) == ["public.folder", "public.folder", "public.jpeg", "public.plain-text"])
}

func temporaryFolder() -> String { NSTemporaryDirectory() + UUID().uuidString }

@Test func savedFiles() throws {
    let folder = temporaryFolder()
    defer { try? FileManager.default.removeItem(atPath: folder) }
    let names = [false, false, true].compactMap { overwrites -> String? in
        let file = SavedFile(folder: folder, name: "a.jpg", overwrites: overwrites)
        file?.finish(isWhole: true)
        return file?.name
    }
    #expect(names == ["a.jpg", "a_1.jpg", "a.jpg"])
    SavedFile(folder: folder, name: "b", overwrites: false)?.finish(isWhole: false)
    #expect(!FileManager.default.fileExists(atPath: folder + "/b"))
    let climbing = SavedFile(folder: folder, name: "../../c", overwrites: false)
    climbing?.finish(isWhole: true)
    #expect(climbing?.name == "c" && FileManager.default.fileExists(atPath: folder + "/c"))
    #expect(SavedFile(folder: folder, name: "..", overwrites: false) == nil && SavedFile(folder: folder, name: "", overwrites: false) == nil)
    #expect(SavedFile(folder: "/dev/null/x", name: "a", overwrites: false) == nil)
}

final class MockLibrary: CameraLibrary, @unchecked Sendable {
    var opens = true, isWhole = true, openCount = 0
    func cameras() -> [Camera] { [camera] }
    func open(_ camera: Camera) -> Int? {
        if opens { openCount += 1 }
        return opens ? 7 : nil
    }
    func close(_ handle: Int) { openCount -= 1 }
    func entries(_ handle: Int) -> [CameraEntry] { ImageCaptureCorePrivateTests.entries }
    func download(_ handle: Int, folder: String, name: String, to descriptor: Int32) -> Bool {
        FileHandle(fileDescriptor: descriptor).write(Data("\(folder)/\(name)".utf8))
        return isWhole
    }
    func read(_ handle: Int, folder: String, name: String, offset: Int64, length: Int) -> [UInt8]? { isWhole ? Array(repeating: 1, count: length) : nil }
    func delete(_ handle: Int, folder: String, name: String) -> Bool { isWhole }
    func eject(_ camera: Camera) -> Bool { isWhole && openCount == 0 }
}

/// Runs jobs when told, in the order they came.
final class Jobs: @unchecked Sendable {
    var jobs: [() -> Void] = []
    func run() { while !jobs.isEmpty { jobs.removeFirst()() } }
}

@Test func sessions() {
    let library = MockLibrary(), jobs = Jobs()
    let connection = CameraConnection(camera: camera, library: library, work: { jobs.jobs.append($0) }, main: { jobs.jobs.append($0) })
    var log: [String] = []
    func open() { connection.open(done: { log.append("open \($0.map(\.rawValue) ?? 0)") }, cataloged: { log.append("items \($0.items.count)") }) }
    func close() { connection.close { log.append("close \($0.map(\.rawValue) ?? 0)") } }
    open()
    #expect(!connection.isOpen && log.isEmpty)
    jobs.run()
    #expect(connection.isOpen && log == ["open 0", "items 4"])
    log = []
    open()
    close()
    #expect(connection.isOpen)
    jobs.run()
    #expect(!connection.isOpen && log == ["open -21347", "close 0"] && library.openCount == 0)
    log = []
    close()
    open()
    close()
    jobs.run()
    #expect(log == ["close -9958", "open -21349", "close 0"] && !connection.isOpen && library.openCount == 0)
    log = []
    library.opens = false
    open()
    jobs.run()
    #expect(log == ["open -9927"] && !connection.isOpen)
    library.opens = true
    log = []
    open()
    jobs.run()
    connection.detach()
    jobs.run()
    #expect(!connection.isOpen && library.openCount == 0)
}

@Test func downloads() throws {
    let library = MockLibrary(), jobs = Jobs(), folder = temporaryFolder()
    defer { try? FileManager.default.removeItem(atPath: folder) }
    let connection = CameraConnection(camera: camera, library: library, work: { jobs.jobs.append($0) }, main: { jobs.jobs.append($0) })
    var log: [String] = []
    func download(_ name: String? = nil, to folder: String = folder) {
        connection.download(entries[2], to: folder, as: name, overwrites: false) { log.append($0 ?? "\($1!.rawValue)") }
        jobs.run()
    }
    download()
    connection.open(done: { _ in }, cataloged: { _ in })
    jobs.run()
    download()
    download("b.jpg")
    download(to: "/dev/null/x")
    library.isWhole = false
    download("c.jpg")
    #expect(log == ["-9958", "a.jpg", "b.jpg", "-21100", "-9934"])
    #expect(try String(contentsOfFile: folder + "/b.jpg", encoding: .utf8) == "/DCIM/100/a.jpg")
    #expect(!FileManager.default.fileExists(atPath: folder + "/c.jpg"))
}

@Test func readingDeletingAndEjecting() {
    let library = MockLibrary(), jobs = Jobs()
    let connection = CameraConnection(camera: camera, library: library, work: { jobs.jobs.append($0) }, main: { jobs.jobs.append($0) })
    var log: [String] = []
    func read(_ offset: Int64, _ length: Int64) { connection.read(entries[2], offset: offset, length: length) { log.append($0.map { "\($0.count)" } ?? "\($1!.rawValue)") } }
    func delete() { connection.delete([entries[2], entries[1]]) { log.append("\($0) \($1?.rawValue ?? 0)") } }
    func eject() { connection.eject(closed: { log.append("closed") }, done: { log.append("eject \($0?.rawValue ?? 0)") }) }
    read(0, 1)
    delete()
    connection.open(done: { _ in }, cataloged: { _ in })
    jobs.run()
    read(0, 2)
    read(3, 9)
    read(4, 9)
    read(5, 1)
    read(-1, 1)
    delete()
    eject()
    jobs.run()
    #expect(log == ["-9958", "[false, false] -9958", "2", "1", "0", "-21449", "-21449", "[true, false] -9941", "closed", "eject 0"])
    log = []
    library.isWhole = false
    eject()
    jobs.run()
    #expect(log == ["eject -21346"])
}

@Test func volumes() throws {
    let root = temporaryFolder(), manager = FileManager.default
    defer { try? manager.removeItem(atPath: root) }
    try manager.createDirectory(atPath: root + "/CARD/DCIM/100", withIntermediateDirectories: true)
    try manager.createDirectory(atPath: root + "/Disk/Files", withIntermediateDirectories: true)
    for path in ["CARD/DCIM/100/a.jpg", "CARD/DCIM/.hidden", "CARD/other.txt", "Disk/Files/b.jpg"] { try Data("12345".utf8).write(to: URL(fileURLWithPath: root + "/" + path)) }
    let library = VolumeLibrary(volumes: root)
    let cameras = library.cameras()
    #expect(cameras.map(\.model) == ["CARD"] && cameras.first?.isStorage == true && cameras.first?.canDelete == true)
    let card = try #require(cameras.first), handle = try #require(library.open(card)), found = library.entries(handle)
    #expect(found.map(\.name) == ["DCIM", "100", "a.jpg"] && found.map(\.folder) == ["/", "/DCIM", "/DCIM/100"] && found.map(\.size) == [0, 0, 5])
    #expect(try #require(found.last).modified > 1_000_000_000)
    #expect(library.read(handle, folder: "/DCIM/100", name: "a.jpg", offset: 1, length: 2) == Array("23".utf8))
    let saved = try #require(SavedFile(folder: root, name: "copy", overwrites: false))
    #expect(library.download(handle, folder: "/DCIM/100", name: "a.jpg", to: saved.descriptor))
    saved.finish(isWhole: true)
    #expect(try String(contentsOfFile: root + "/copy", encoding: .utf8) == "12345")
    #expect(library.delete(handle, folder: "/DCIM/100", name: "a.jpg") && !library.delete(handle, folder: "/DCIM/100", name: "a.jpg"))
    #expect(library.open(Camera(model: "x", port: "disk:/none", mountPoint: root + "/none")) == nil)
}
