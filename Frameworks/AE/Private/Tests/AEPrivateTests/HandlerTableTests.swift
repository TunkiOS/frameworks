import AEPrivate
import Testing

@Suite struct HandlerTableTests {
    private let first = fourCharCode("aaaa"), second = fourCharCode("bbbb")

    @Test func installing() {
        var table = HandlerTable()
        #expect(table.entry(first: first, second: second) == nil)
        table.install(HandlerEntry(handler: 1, context: 2), first: first, second: second)
        table.install(HandlerEntry(handler: 3, context: 4, takesDescriptor: true), first: first, second: second)
        #expect(table.entry(first: first, second: second) == HandlerEntry(handler: 3, context: 4, takesDescriptor: true))
    }

    @Test func removing() {
        var table = HandlerTable()
        let missing = table.remove(first: first, second: second, handler: 0)
        #expect(!missing)
        table.install(HandlerEntry(handler: 1, context: 0), first: first, second: second)
        // Another function is no error, and leaves the entry.
        let other = table.remove(first: first, second: second, handler: 9)
        #expect(other && table.entry(first: first, second: second) != nil)
        let own = table.remove(first: first, second: second, handler: 1)
        #expect(own && table.entry(first: first, second: second) == nil)
        table.install(HandlerEntry(handler: 1, context: 0), first: first, second: second)
        let any = table.remove(first: first, second: second, handler: 0)
        #expect(any && table.entry(first: first, second: second) == nil)
    }

    @Test func wildcards() {
        var table = HandlerTable()
        table.install(HandlerEntry(handler: 4, context: 0), first: Code.wildcard, second: Code.wildcard)
        #expect(table.lookup(first: first, second: second)?.handler == 4)
        table.install(HandlerEntry(handler: 3, context: 0), first: Code.wildcard, second: second)
        #expect(table.lookup(first: first, second: second)?.handler == 3)
        table.install(HandlerEntry(handler: 2, context: 0), first: first, second: Code.wildcard)
        #expect(table.lookup(first: first, second: second)?.handler == 2)
        table.install(HandlerEntry(handler: 1, context: 0), first: first, second: second)
        #expect(table.lookup(first: first, second: second)?.handler == 1)
        // Asking for a pair, unlike looking for one, doesn't consider wildcards.
        #expect(table.entry(first: second, second: first) == nil)
    }
}
