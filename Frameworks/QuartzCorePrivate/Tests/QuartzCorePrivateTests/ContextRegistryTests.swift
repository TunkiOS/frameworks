import Testing
@testable import QuartzCorePrivate

@Suite struct ContextRegistryTests {
    private final class Thing {}

    @Test func registeredObjectsAreFoundById() {
        let registry = ContextRegistry()
        let thing = Thing()
        let id = registry.register(thing)
        #expect(id != 0)
        #expect(registry.object(id) === thing)
        #expect(registry.all().count == 1)
    }

    @Test func idsAreUnique() {
        let registry = ContextRegistry()
        let things = (0..<50).map { _ in Thing() }
        let ids = Set(things.map { registry.register($0) })
        #expect(ids.count == 50)
    }

    @Test func removedAndReleasedObjectsAreGone() {
        let registry = ContextRegistry()
        let thing = Thing()
        let id = registry.register(thing)
        registry.remove(id)
        #expect(registry.object(id) == nil)
        var temporary: Thing? = Thing()
        let other = registry.register(temporary!)
        temporary = nil
        #expect(registry.object(other) == nil)
        #expect(registry.all().isEmpty)
    }
}
