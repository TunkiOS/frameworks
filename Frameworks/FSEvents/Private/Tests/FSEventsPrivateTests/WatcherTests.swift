import FSEventsPrivate
import Testing

@Suite struct WatcherTests {
    func files() -> FakeFiles {
        let files = FakeFiles()
        files.add("/r", .directory)
        files.add("/r/sub", .directory)
        return files
    }

    @Test func pathsAreResolvedWhereSomethingIs() {
        let watcher = Watcher(paths: ["/r/sub/", "/missing/"], files: files())
        #expect(watcher.paths == ["/r/sub", "/missing"])
        #expect(watcher.latestEventID == sinceNow)
    }

    @Test func directoriesAreToldOnceEach() {
        let files = files()
        var watcher = Watcher(paths: ["/r"], files: files)
        watcher.begin()
        let told1 = watcher.poll()
        #expect(told1.isEmpty)
        files.add("/r/a", size: 1)
        files.add("/r/b")
        files.add("/r/sub/c")
        let events = watcher.poll()
        #expect(events.map(\.path) == ["/r/", "/r/sub/"])
        #expect(events.allSatisfy { $0.flags.isEmpty })
        #expect(events[0].id < events[1].id)
        #expect(watcher.latestEventID == events[1].id)
        let told2 = watcher.poll()
        #expect(told2.isEmpty)
    }

    @Test func fileEventsNameTheItems() {
        let files = files()
        var watcher = Watcher(paths: ["/r"], options: .fileEvents, files: files)
        watcher.begin()
        let number = files.add("/r/a", size: 1)
        var events = watcher.poll()
        #expect(events.map(\.path) == ["/r/a"])
        #expect(events[0].flags == [.created, .modified, .isFile])
        #expect(events[0].fileID == number)
        files.move("/r/a", to: "/r/sub/b")
        events = watcher.poll()
        #expect(events.map(\.path) == ["/r/a", "/r/sub/b"])
        #expect(events.allSatisfy { $0.flags == [.renamed, .isFile] })
        files.change("/r/sub/b") { $0.mode = 0o600 }
        let told3 = watcher.poll()
        #expect(told3.map(\.flags) == [[.ownerChanged, .isFile]])
        files.remove("/r/sub/b")
        let told4 = watcher.poll()
        #expect(told4.map(\.flags) == [[.removed, .isFile]])
    }

    @Test func renameIsToldInBothDirectories() {
        let files = files()
        files.add("/r/a")
        var watcher = Watcher(paths: ["/r"], files: files)
        watcher.begin()
        files.move("/r/a", to: "/r/sub/b")
        let told5 = watcher.poll()
        #expect(told5.map(\.path) == ["/r/", "/r/sub/"])
    }

    @Test func nothingIsToldBeforeBeginOrAfterEnd() {
        let files = files()
        var watcher = Watcher(paths: ["/r"], files: files)
        files.add("/r/a")
        let told6 = watcher.poll()
        #expect(told6.isEmpty)
        watcher.begin()
        watcher.end()
        files.add("/r/b")
        let told7 = watcher.poll()
        #expect(told7.isEmpty)
        watcher.begin()
        let told8 = watcher.poll()
        #expect(told8.isEmpty)
    }

    @Test func excludedPlacesAreNotLookedAt() {
        let files = files()
        var watcher = Watcher(paths: ["/r"], options: .fileEvents, files: files)
        let took9 = watcher.exclude(["/r/sub"])
        #expect(took9)
        watcher.begin()
        files.add("/r/sub/hidden")
        files.add("/r/seen")
        let told10 = watcher.poll()
        #expect(told10.map(\.path) == ["/r/seen"])
    }

    @Test func exclusionsHaveALimit() {
        var watcher = Watcher(paths: ["/r"], files: files())
        let took11 = watcher.exclude([])
        #expect(!took11)
        let took12 = watcher.exclude((0..<8).map { "/r/x\($0)" })
        #expect(took12)
        let took13 = watcher.exclude((0..<9).map { "/r/x\($0)" })
        #expect(!took13)
    }

    @Test func rootThatMovesAwayIsToldWhenAsked() {
        let files = files()
        var watcher = Watcher(paths: ["/r/sub"], options: .watchRoot, files: files)
        watcher.begin()
        files.move("/r/sub", to: "/r/sub2")
        let events = watcher.poll()
        #expect(events.map(\.path) == ["/r/sub"])
        #expect(events[0].flags == .rootChanged)
        let told14 = watcher.poll()
        #expect(told14.isEmpty)
    }

    @Test func rootThatAppearsIsToldByThePathGiven() {
        let files = files()
        var watcher = Watcher(paths: ["/r/later/"], options: .watchRoot, files: files)
        watcher.begin()
        files.add("/r/later", .directory)
        let told15 = watcher.poll()
        #expect(told15.map(\.path) == ["/r/later"])
        files.add("/r/later/a")
        let told16 = watcher.poll()
        #expect(told16.map(\.path) == ["/r/later/"])
    }

    @Test func rootChangesAreSilentWhenNotAskedFor() {
        let files = files()
        var watcher = Watcher(paths: ["/r/sub"], files: files)
        watcher.begin()
        files.remove("/r/sub")
        let told17 = watcher.poll()
        #expect(told17.isEmpty)
    }

    @Test func historyIsDoneAtOnce() {
        var watcher = Watcher(paths: ["/r"], since: 5, files: files())
        #expect(watcher.latestEventID == 5)
        let events = watcher.poll()
        #expect(events.map(\.path) == ["/r"])
        #expect(events[0].flags == .historyDone)
        #expect(watcher.latestEventID == events[0].id)
        let told18 = watcher.poll()
        #expect(told18.isEmpty)
    }

    @Test func numbersGrowAcrossWatchers() {
        let files = files()
        var first = Watcher(paths: ["/r"], files: files), second = Watcher(paths: ["/r/sub"], files: files)
        first.begin()
        second.begin()
        files.add("/r/sub/a")
        let one = first.poll(), two = second.poll()
        #expect(one.count == 1 && two.count == 1)
        #expect(one[0].id < two[0].id)
        #expect(EventClock.current >= two[0].id)
    }

    @Test func descriptionListsThePaths() {
        var watcher = Watcher(paths: ["/r", "/missing"], options: [.watchRoot, .fileEvents], files: files())
        _ = watcher.exclude(["/r/sub"])
        let text = watcher.description(address: 0x1000, latency: 1.5)
        #expect(text.hasPrefix("FSEventStreamRef @ 0x1000:\n"))
        #expect(text.contains("   numPathsToWatch = 2\n"))
        #expect(text.contains("        pathsToWatch[0] = '/r'\n"))
        #expect(text.contains("        pathsToWatch[1] = '/missing'\n"))
        #expect(text.contains("   numPathsToExclude = 1\n"))
        #expect(text.contains("   latestEventId = -1\n"))
        #expect(text.contains("   latency = 1500000 (microseconds)\n"))
        #expect(text.hasSuffix("   flags = 0x00000014\n"))
    }
}
