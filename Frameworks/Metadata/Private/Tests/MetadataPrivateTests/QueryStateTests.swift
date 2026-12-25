import Testing
import MetadataPrivate

@Suite struct QueryStateTests {
    // Observed on macOS 27.0: the batching parameters of a new query.
    @Test func defaults() {
        let state = QueryState()
        #expect(state.phase == .idle)
        #expect(!state.isGatheringComplete)
        #expect(state.maximumCount == nil)
        #expect(state.batching.firstMaximumCount == 5000)
        #expect(state.batching.firstMaximumMilliseconds == 200)
        #expect(state.batching.progressMaximumCount == 50000)
        #expect(state.batching.progressMaximumMilliseconds == 1000)
        #expect(state.batching.updateMaximumCount == 5000)
        #expect(state.batching.updateMaximumMilliseconds == 1000)
    }

    // Observed: a query that is run answers true, and true again while it gathers; then progress and the
    // finish are told, in that order.
    @Test func runsOnce() {
        var state = QueryState()
        let started = state.execute(wantsUpdates: true)
        let again = state.execute(wantsUpdates: false)
        #expect(started && again)
        #expect(state.phase == .gathering)
        #expect(state.wantsUpdates)
        #expect(!state.isGatheringComplete)
        let events = state.finishGathering()
        #expect(events == [.progress, .finish])
        #expect(state.isGatheringComplete)
        let none = state.finishGathering()
        #expect(none.isEmpty)
        let afterwards = state.execute(wantsUpdates: false)
        #expect(!afterwards)
    }

    // Observed: stopping makes the gathering count as over, also before the query was run, and a stopped
    // query does not start.
    @Test func stops() {
        var state = QueryState()
        state.stop()
        #expect(state.isGatheringComplete)
        let started = state.execute(wantsUpdates: false)
        #expect(!started)
        #expect(state.phase == .stopped)
    }

    @Test func stoppingWhileGatheringTellsNothingMore() {
        var state = QueryState()
        _ = state.execute(wantsUpdates: false)
        state.stop()
        let events = state.finishGathering()
        #expect(events.isEmpty)
        #expect(state.isGatheringComplete)
    }

    @Test func updatesNest() {
        var state = QueryState()
        #expect(!state.updatesAreDisabled)
        state.disableUpdates()
        state.disableUpdates()
        state.enableUpdates()
        #expect(state.updatesAreDisabled)
        state.enableUpdates()
        state.enableUpdates()
        #expect(!state.updatesAreDisabled)
        state.disableUpdates()
        #expect(state.updatesAreDisabled)
    }
}
