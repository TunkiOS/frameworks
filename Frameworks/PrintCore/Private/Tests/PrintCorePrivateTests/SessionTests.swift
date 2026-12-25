import PrintCorePrivate
import Testing

@Suite struct SessionTests {
    @Test func `pages are inside a document`() throws {
        var state = SessionState()
        #expect(throws: PrintStatus.outOfScope) { try state.beginPage() }
        #expect(throws: PrintStatus.outOfScope) { try state.endDocument() }
        try state.beginDocument()
        #expect(throws: PrintStatus.outOfScope) { try state.beginDocument() }
        #expect(throws: PrintStatus.outOfScope) { try state.endPage() }
        try state.beginPage()
        #expect(throws: PrintStatus.outOfScope) { try state.endDocument() }
        try state.endPage()
        let result = try state.endDocument()
        #expect(result == .success)
        #expect(state.stage == .idle)
    }

    @Test func `a document forgets the error before it, and keeps its own`() throws {
        var state = SessionState()
        state.error = PrintStatus(code: 128)
        try state.beginDocument()
        #expect(state.error == .success)
        state.error = PrintStatus(code: -5)
        try state.beginPage()
        try state.endPage()
        #expect(state.error.code == -5)
        state.failDocument(.noDefaultPrinter)
        #expect(state.stage == .idle)
        #expect(state.error == .noDefaultPrinter)
    }

    @Test func `another error comes back at the end`() throws {
        var state = SessionState()
        try state.beginDocument()
        state.error = PrintStatus(code: -5)
        try state.beginPage()
        #expect(throws: PrintStatus.outOfScope) { try state.endDocument() }
        try state.endPage()
        let result = try state.endDocument()
        #expect(result.code == -5)
        #expect(state.stage == .idle)
    }

    @Test(arguments: [false, true]) func `a cancelled document ends from anywhere`(inPage: Bool) throws {
        var state = SessionState()
        try state.beginDocument()
        if inPage { try state.beginPage() }
        state.error = .cancelled
        #expect(throws: PrintStatus.cancelled) { try state.beginPage() }
        #expect(throws: PrintStatus.cancelled) { try state.endPage() }
        let result = try state.endDocument()
        #expect(result == .cancelled)
        #expect(state.stage == .idle)
        // It stays cancelled until the error is taken back.
        #expect(throws: PrintStatus.cancelled) { try state.beginPage() }
        state.error = .success
        #expect(throws: PrintStatus.outOfScope) { try state.endDocument() }
    }
}
