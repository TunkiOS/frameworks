import BackgroundAssetsPrivate
import Testing

@Test func turns() {
    var list = DownloadList()
    #expect(list.next() == nil)
    for (name, priority) in [("a", 0), ("b", 5), ("c", 5)] { #expect(list.schedule(name, priority: priority, isEssential: false) == nil) }
    #expect(list.schedule("a", priority: 0, isEssential: false) == .alreadyScheduled)
    #expect(list.schedule("d", priority: 0, isEssential: true) == .essentialNotPermitted && list.identifiers == ["a", "b", "c"])
    #expect(list.next() == "b" && list.next() == nil)
    #expect(list.remove("b") == nil && list.remove("b") == .notScheduled)
    #expect(list.next() == "c" && list.remove("c") == nil && list.next() == "a" && list.remove("a") == nil && list.next() == nil)
}

@Test func foreground() {
    var list = DownloadList()
    #expect(list.schedule("a", priority: 0, isEssential: false) == nil && list.schedule("b", priority: 0, isEssential: false) == nil)
    #expect(list.startForeground("b", priority: 0, isEssential: false) == nil && list.startForeground("b", priority: 0, isEssential: false) == .alreadyScheduled)
    #expect(list.startForeground("c", priority: 0, isEssential: false) == nil && list.startForeground("d", priority: 0, isEssential: true) == .essentialNotPermitted)
    // Those in the foreground don't hold up the others.
    #expect(list.next() == "a" && list.next() == nil && list.identifiers == ["a", "b", "c"])
}
