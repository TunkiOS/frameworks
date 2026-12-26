import Testing
@testable import CarbonCorePrivate

// The order in which components are found, and their instances, as observed on macOS 27.0.

@Suite struct ComponentRegistryTests {

    private var registry = ComponentRegistry()
    private let any = ComponentDescriptor(type: 0, subtype: 0, manufacturer: 0)

    private mutating func add(_ type: UInt32, _ subtype: UInt32, _ manufacturer: UInt32 = 1, flags: UInt32 = 0, last: Bool = false) -> UInt {
        registry.register(ComponentDescriptor(type: type, subtype: subtype, manufacturer: manufacturer, flags: flags), routine: 1, afterExisting: last)
    }
    private func order(_ wanted: ComponentDescriptor) -> [UInt] {
        var found: [UInt] = []
        while let next = registry.next(after: found.last ?? 0, wanted) { found.append(next) }
        return found
    }

    @Test mutating func order() {
        let b = add(1, 2), a = add(1, 1), newer = add(1, 2), last = add(1, 1, last: true)
        check(order(any) == [a, newer, b, last])
        check(order(ComponentDescriptor(type: 1, subtype: 2, manufacturer: 0)) == [newer, b])
        check(registry.count(any) == 4)
    }

    @Test mutating func flags() {
        let plain = add(1, 1), flagged = add(1, 1, flags: 4)
        check(order(ComponentDescriptor(type: 0, subtype: 0, manufacturer: 0, flags: 4, mask: 4)) == [flagged])
        check(order(ComponentDescriptor(type: 0, subtype: 0, manufacturer: 0, flags: 0, mask: 4)) == [plain])
    }

    @Test mutating func defaults() {
        let first = add(1, 1), second = add(1, 1), other = add(1, 0)
        check(order(any) == [other, second, first])
        check(registry.setDefault(first, []) == 0 && order(any) == [other, first, second])
        check(registry.setDefault(second, .subtype) == 0 && order(any) == [second, other, first])
        check(registry.setDefault(999, []) == ComponentStatus.invalidID)
    }

    @Test mutating func capturing() {
        let component = add(1, 1)
        check(registry.capture(component) && !registry.capture(component) && order(any).isEmpty)
        check(registry.open(component) != nil)
        check(registry.uncapture(component) == 0 && order(any) == [component])
        check(registry.uncapture(component) == ComponentStatus.notCaptured)
    }

    @Test mutating func instances() throws {
        let component = add(1, 1), seed = registry.seed, opened = registry.open(component), instance = try #require(opened)
        check(registry.instanceCount(component) == 1 && registry.component(instance) == component)
        check(registry.unregister(component) == ComponentStatus.hasInstances && registry.seed == seed)
        registry.setError(-5, of: instance)
        check(registry.takeError(of: instance) == -5 && registry.takeError(of: instance) == 0)
        registry.close(instance)
        check(registry.unregister(component) == 0 && registry.seed != seed && registry.seed(of: 1) == 2)
        check(registry.unregister(component) == ComponentStatus.invalidID && registry.open(component) == nil)
    }
}
