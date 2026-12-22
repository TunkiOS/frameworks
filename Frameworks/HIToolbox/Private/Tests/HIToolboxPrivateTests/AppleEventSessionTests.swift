import HIToolboxPrivate
import Testing

// Spec: a server application's Apple event handling state, as recorded
// from the system Carbon on macOS 27.0.1 with black-box programs.

@Test func interactionLevel() {
    let session = AppleEventSession<String, Int>()
    #expect(session.interactionLevel == 2)
    #expect(session.setInteractionLevel(0))
    #expect(session.interactionLevel == 0)
    #expect(!session.setInteractionLevel(3))
    #expect(!session.setInteractionLevel(7))
    #expect(session.interactionLevel == 0)
    #expect(session.setInteractionLevel(-1))
    #expect(session.interactionLevel == -1)
}

@Test func currentEventDuringHandling() {
    let session = AppleEventSession<String, Int>()
    #expect(session.current == nil)
    let outcome = session.handle("first", identity: 1) { () -> String? in
        let outer = session.current
        let inner = session.handle("second", identity: 2) { session.current }
        #expect(inner.result == "second")
        #expect(session.current == "first")
        return outer
    }
    #expect(outcome.result == "first")
    #expect(!outcome.suspended)
    #expect(session.current == nil)
}

@Test func suspendingAndResuming() {
    let session = AppleEventSession<String, Int>()
    let outcome = session.handle("event", identity: 1) { () -> String? in
        // Another event is left alone.
        session.suspend(2)
        #expect(session.current == "event")
        session.suspend(1)
        return session.current
    }
    #expect(outcome.result == nil)
    #expect(outcome.suspended)
    #expect(session.isSuspended(1))

    session.setCurrent("copy", identity: 1)
    #expect(session.current == "copy")
    #expect(session.resume(1))
    #expect(session.current == nil)
    #expect(!session.isSuspended(1))
    // An event not suspended cannot be resumed.
    #expect(!session.resume(1))
    #expect(!session.resume(3))
}
