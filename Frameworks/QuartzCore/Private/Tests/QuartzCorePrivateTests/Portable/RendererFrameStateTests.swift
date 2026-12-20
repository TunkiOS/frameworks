import Testing
import QuartzCorePrivate

@Test func rendererUpdateRegion() {
    let state = RendererFrameState<Double>()
    state.bounds = .init(x: 0, y: 0, width: 10, height: 10)
    state.begin()
    #expect(state.update == state.bounds)
    state.add(.init(x: 5, y: 5, width: 10, height: 10))
    #expect(state.update == .init(x: 0, y: 0, width: 15, height: 15))
    state.end()
    #expect(state.update == nil)
    state.begin()
    #expect(state.update == nil)
    state.changedDestination()
    state.begin()
    #expect(state.update == state.bounds)
}
