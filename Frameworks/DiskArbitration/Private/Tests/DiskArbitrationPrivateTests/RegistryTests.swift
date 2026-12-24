import DiskArbitrationPrivate
import Testing

@Suite struct RegistryTests {
    @Test func arrivalsArePeeksInOrderThenAppeared() {
        var registry = Registry()
        registry.register(Registration(kind: .appeared, function: 1, context: 0))
        registry.register(Registration(kind: .peek, function: 2, context: 0, order: 5))
        registry.register(Registration(kind: .peek, function: 3, context: 0, order: -1))
        registry.register(Registration(kind: .peek, function: 4, context: 0, order: 5))
        registry.register(Registration(kind: .disappeared, function: 5, context: 0))
        registry.register(Registration(kind: .mountApproval, function: 6, context: 0))
        registry.register(Registration(kind: .appeared, function: 7, context: 0))
        let slice = sample.description(of: .named(DiskName("disk4s1")))
        #expect(registry.arrivals(for: slice).map(\.function) == [3, 2, 4, 1, 7])
    }

    @Test func patternsChooseDisks() {
        var registry = Registry()
        registry.register(Registration(kind: .appeared, function: 1, context: 0, pattern: [DescriptionKey.mediaWhole: .flag(true)]))
        registry.register(Registration(kind: .appeared, function: 2, context: 0, pattern: [DescriptionKey.volumeMountable: .flag(true)]))
        #expect(registry.arrivals(for: sample.description(of: .named(DiskName("disk4")))).map(\.function) == [1])
        #expect(registry.arrivals(for: sample.description(of: .named(DiskName("disk4s1")))).map(\.function) == [2])
        #expect(registry.arrivals(for: nil).isEmpty)
    }

    @Test func registeringTwiceChangesNothing() {
        var registry = Registry()
        let first = registry.register(Registration(kind: .appeared, function: 1, context: 9))
        let again = registry.register(Registration(kind: .appeared, function: 1, context: 9))
        let otherContext = registry.register(Registration(kind: .appeared, function: 1, context: 8))
        let otherKind = registry.register(Registration(kind: .disappeared, function: 1, context: 9))
        #expect(first && !again && otherContext && otherKind)
        #expect(registry.registrations.count == 3)
    }

    @Test func unregisteringTakesAFunctionWithItsContext() {
        var registry = Registry()
        registry.register(Registration(kind: .appeared, function: 1, context: 9))
        registry.register(Registration(kind: .disappeared, function: 1, context: 9))
        registry.register(Registration(kind: .appeared, function: 1, context: 8))
        registry.register(Registration(kind: .unmountApproval, function: 1, context: 9))
        registry.unregister(function: 1, context: 9)
        #expect(registry.registrations.map(\.kind) == [.appeared, .unmountApproval])
        registry.unregister(function: 1, context: 9, approvals: true)
        #expect(registry.registrations.map(\.context) == [8])
        #expect(CallbackKind.ejectApproval.isApproval && !CallbackKind.peek.isApproval)
    }
}
