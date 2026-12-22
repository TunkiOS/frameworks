import GraphiteCore
import GraphiteViews
import HIToolboxPrivate
import Testing

// HIObject's class model. The expectations come from Apple's HIObject
// reference and from black-box runs of the system's HIToolbox on macOS 27.0.1
// (arm64): class registration rules, construction order, the instance data
// each class keeps, the order delegates see events, and what destruction
// does to them.

private let testEvent = EventType(eventClass: "test", kind: 1)

/// A class handler that records what it is called with. Construction
/// leaves `instance` as the instance data, unless it is nil.
private final class Recorder {
    var log: [String] = []

    func handler(_ name: String, instance: UInt?, constructStatus: Int32 = 0,
                 types: Set<EventType> = [HIObjectEvent.construct, HIObjectEvent.destruct, HIObjectEvent.initialize, testEvent],
                 handles: Set<EventType> = []) -> HIObjectClassHandler {
        HIObjectClassHandler(types: types, constructData: 7, construct: { [self] event in
            log.append("\(name) construct")
            if constructStatus == 0, let instance {
                event.setParameter(HIObjectEvent.instanceParameter, type: HIObjectEvent.pointerType,
                                   bytes: withUnsafeBytes(of: instance) { Array($0) })
            }
            return constructStatus
        }, install: { [self] target, userData in
            _ = target.install(key: EventHandlerKey(procedure: UInt(name.hashValue.magnitude), userData: userData),
                               types: types.subtracting([HIObjectEvent.construct])) { event, next in
                self.log.append("\(name) kind \(event.event.type.kind) data \(userData)")
                if handles.contains(event.event.type) { return .handled }
                if event.event.type == HIObjectEvent.initialize { return next(event) }
                return .notHandled
            }
        })
    }

    /// An object at an address of its own, as tests run side by side.
    func object(_ type: HIObjectClassRecord?) -> HIObjectInstance {
        let address = UInt(bitPattern: UnsafeMutableRawPointer.allocate(byteCount: 1, alignment: 1))
        return HIObjectInstance(address: address, objectClass: type)
    }
}

private func event(_ type: EventType) -> EventReference { EventReference(CarbonEvent(type: type, time: 0)) }

private func status<T>(_ result: Result<T, ToolboxStatus>) -> Int32 {
    if case .failure(let failure) = result { return failure.status }
    return 0
}

@Test func registrationFollowsTheClassRules() throws {
    let registry = HIObjectClassRegistry()
    let recorder = Recorder()
    let base = try registry.register("org.test.base", base: nil, options: 0, handler: recorder.handler("base", instance: 1)).get()
    #expect(status(registry.register("org.test.base", base: nil, options: 0, handler: nil)) == HIObjectStatus.classExists)
    #expect(status(registry.register("org.test.orphan", base: "org.test.missing", options: 0, handler: nil)) == HIObjectStatus.parameter)
    #expect(status(registry.register("org.test.option", base: nil, options: 2, handler: nil)) == HIObjectStatus.parameter)
    // A handler has to take construct and destruct; an abstract class has none.
    let constructOnly = recorder.handler("x", instance: nil, types: [HIObjectEvent.construct])
    #expect(status(registry.register("org.test.partial", base: nil, options: 0, handler: constructOnly)) == HIObjectStatus.parameter)
    #expect(status(registry.register("org.test.abstract", base: nil, options: 0, handler: nil)) == 0)
    let single = try registry.register("org.test.single", base: nil, options: HIObjectClassRegistry.singletonOption,
                                       handler: recorder.handler("single", instance: nil)).get()
    #expect(single.isSingleton)
    #expect(status(registry.register("org.test.subsingle", base: "org.test.single", options: 0, handler: nil))
        == HIObjectStatus.cannotSubclassSingleton)

    let sub = try registry.register("org.test.sub", base: "org.test.base", options: 0, handler: nil).get()
    #expect(registry.unregister(base) == HIObjectStatus.classHasSubclasses)
    let object = recorder.object(sub)
    #expect(registry.unregister(base) == HIObjectStatus.classHasSubclasses)
    #expect(registry.unregister(sub) == HIObjectStatus.classHasInstances)
    _ = object.destroy { event(HIObjectEvent.destruct) }
    #expect(registry.unregister(sub) == 0)
    #expect(registry.unregister(sub) == HIObjectStatus.parameter)
    #expect(registry.unregister(base) == 0)
    #expect(registry["org.test.base"] == nil)
}

@Test func constructionRunsFromTheBaseAndKeepsEachClassesData() throws {
    let registry = HIObjectClassRegistry()
    let recorder = Recorder()
    _ = try registry.register("org.test.base", base: nil, options: 0, handler: recorder.handler("base", instance: 0xB)).get()
    _ = try registry.register("org.test.middle", base: "org.test.base", options: 0, handler: nil).get()
    let leaf = try registry.register("org.test.leaf", base: "org.test.middle", options: 0, handler: recorder.handler("leaf", instance: nil)).get()
    let object = recorder.object(leaf)
    #expect(object.construct { event(HIObjectEvent.construct) } == 0)
    #expect(recorder.log == ["base construct", "leaf construct"])
    #expect(object.instanceData(for: "org.test.base") == 0xB)
    // Construction that leaves no instance data: none to cast to, and the
    // handler gets the registration's data instead.
    #expect(object.instanceData(for: "org.test.leaf") == nil)
    #expect(object.isOfClass("org.test.base") && object.isOfClass("org.test.middle") && object.isOfClass("org.test.leaf"))
    #expect(!object.isOfClass("com.apple.hiobject"))

    recorder.log = []
    #expect(object.initialize(with: event(HIObjectEvent.initialize)) == 0)
    #expect(recorder.log == ["leaf kind 2 data 7", "base kind 2 data 11"])

    recorder.log = []
    #expect(object.destroy { event(HIObjectEvent.destruct) }.isEmpty)
    #expect(recorder.log == ["leaf kind 3 data 7", "base kind 3 data 11"])
}

@Test func constructionStopsAtTheFirstFailure() throws {
    let registry = HIObjectClassRegistry()
    let recorder = Recorder()
    _ = try registry.register("org.test.base", base: nil, options: 0, handler: recorder.handler("base", instance: nil, constructStatus: -1234)).get()
    let leaf = try registry.register("org.test.leaf", base: "org.test.base", options: 0, handler: recorder.handler("leaf", instance: 1)).get()
    let object = recorder.object(leaf)
    #expect(object.construct { event(HIObjectEvent.construct) } == -1234)
    #expect(recorder.log == ["base construct"])
    _ = object.destroy { event(HIObjectEvent.destruct) }
}

@Test func delegatesSeeEventsInTheirOrder() throws {
    let registry = HIObjectClassRegistry()
    let recorder = Recorder()
    let type = try registry.register("org.test.a", base: nil, options: 0, handler: nil).get()
    let object = recorder.object(type)
    let first = recorder.object(type), second = recorder.object(type), third = recorder.object(type)
    for (delegate, name) in [(object, "object"), (first, "first"), (second, "second"), (third, "third")] {
        _ = delegate.target.install(key: EventHandlerKey(procedure: 1, userData: delegate.address), types: [testEvent]) { _, _ in
            recorder.log.append(name)
            #expect(EventDispatchTarget.recipient === object.target)
            return .notHandled
        }
    }
    #expect(object.addDelegate(first, at: .before) == 0)
    #expect(object.addDelegate(second, at: .before) == 0)
    #expect(object.addDelegate(first, at: .before) == HIObjectStatus.delegateAlreadyExists)
    #expect(object.addDelegate(first, at: .after) == 0)
    #expect(object.addDelegate(third, at: .after) == 0)
    #expect(object.addDelegate(object, at: .after) == HIObjectStatus.parameter)
    #expect(object.delegates(at: .before).map(\.address) == [second.address, first.address])
    #expect(object.delegates(at: .after).map(\.address) == [first.address, third.address])

    if case .notHandled = object.target.send(event(testEvent)) {} else { Issue.record("Expected no handler to take the event") }
    #expect(recorder.log == ["second", "first", "object", "first", "third"])

    #expect(object.removeDelegate(first, at: nil) == 2)
    #expect(object.removeDelegate(first, at: .before) == 0)
    #expect(object.removeDelegate(third, at: .before) == 0)
    #expect(object.removeDelegate(third, at: .after) == 1)
    for each in [object, first, second, third] { _ = each.destroy { event(HIObjectEvent.destruct) } }
}

@Test func aHandledEventStopsAtTheDelegateThatTookIt() throws {
    let recorder = Recorder()
    let object = recorder.object(nil), before = recorder.object(nil), after = recorder.object(nil)
    for (each, name, handles) in [(object, "object", false), (before, "before", true), (after, "after", false)] {
        _ = each.target.install(key: EventHandlerKey(procedure: 1, userData: each.address), types: [testEvent]) { _, _ in
            recorder.log.append(name)
            return handles ? .handled : .notHandled
        }
    }
    _ = object.addDelegate(before, at: .before)
    _ = object.addDelegate(after, at: .after)
    if case .handled = object.target.send(event(testEvent)) {} else { Issue.record("Expected the delegate to take it") }
    #expect(recorder.log == ["before"])
    recorder.log = []
    if case .handled = object.target.send(event(testEvent), toAllHandlers: true) {} else { Issue.record("Expected it handled") }
    #expect(recorder.log == ["before", "object", "after"])
    for each in [object, before, after] { _ = each.destroy { event(HIObjectEvent.destruct) } }
}

@Test func destructionReachesDelegatesBeforeTheObjectOnly() throws {
    let recorder = Recorder()
    let object = recorder.object(nil), before = recorder.object(nil), after = recorder.object(nil)
    for (each, name) in [(object, "object"), (before, "before"), (after, "after")] {
        _ = each.target.install(key: EventHandlerKey(procedure: 1, userData: each.address), types: [HIObjectEvent.destruct]) { _, _ in
            recorder.log.append(name)
            return .handled
        }
    }
    _ = object.addDelegate(before, at: .before)
    _ = object.addDelegate(after, at: .after)
    _ = object.addDelegate(before, at: .after)
    let removed = object.destroy { event(HIObjectEvent.destruct) }
    #expect(recorder.log == ["before", "object"])
    #expect(removed.map(\.address).sorted() == [before.address, before.address, after.address].sorted())
    #expect(HIObjectInstance.at(object.address) == nil)
    #expect(HIObjectInstance.at(before.address) === before)
    for each in [before, after] { _ = each.destroy { event(HIObjectEvent.destruct) } }
}

@Test func coordinateSpacesConvertThroughGlobalPoints() {
    let spaces = CoordinateSpaces()
    let global = CoordinateSpaceKind.global72DPI.rawValue, pixel = CoordinateSpaceKind.screenPixel.rawValue
    let window = CoordinateSpaceKind.window.rawValue, view = CoordinateSpaceKind.view.rawValue
    // Without a display, a pixel is a point.
    #expect(spaces.convert(point: (10.5, 20.25), from: (global, 0), to: (pixel, 0))! == (10.5, 20.25))
    // A window or view nothing can place, and an unknown space, leave the value alone.
    #expect(spaces.convert(point: (1, 2), from: (window, 0), to: (global, 0)) == nil)
    #expect(spaces.convert(point: (1, 2), from: (5, 0), to: (global, 0)) == nil)
    #expect(spaces.convert(size: (3, 4), from: (global, 0), to: (view, 9)) == nil)

    spaces.screenScale = 2
    spaces.setResolver({ $0 == 1 ? CoordinateSpaceFrame(origin: (100, 50)) : nil }, for: .window)
    spaces.setResolver({ $0 == 2 ? CoordinateSpaceFrame(origin: (110, 80), scale: 0.5) : nil }, for: .view)
    #expect(spaces.convert(point: (10, 20), from: (global, 0), to: (pixel, 0))! == (20, 40))
    #expect(spaces.convert(point: (10, 20), from: (window, 1), to: (global, 0))! == (110, 70))
    #expect(spaces.convert(point: (110, 70), from: (global, 0), to: (window, 1))! == (10, 20))
    #expect(spaces.convert(point: (10, 30), from: (window, 1), to: (view, 2))! == (0, 0))
    #expect(spaces.convert(point: (1, 2), from: (window, 3), to: (global, 0)) == nil)
    #expect(spaces.convert(size: (3, 4), from: (global, 0), to: (pixel, 0))! == (6, 8))
    #expect(spaces.convert(size: (6, 8), from: (view, 2), to: (pixel, 0))! == (24, 32))
    spaces.screenScale = 0
    #expect(spaces.screenScale == 1)
}

@Test func menuTrackingReportsOnlyOpenMenus() throws {
    let tracking = MenuTracking()
    #expect(status(tracking.state(of: nil)) == MenuTracking.menuNotFound)
    #expect(status(tracking.state(of: 0x1234)) == MenuTracking.menuInvalid)
    tracking.setMenuValidator { $0 == 0x1000 || $0 == 0x2000 }
    #expect(status(tracking.state(of: 0x1000)) == MenuTracking.menuNotFound)
    let outer = MenuTrackingState(menu: 0x1000, itemSelected: 2, itemUnderMouse: 2, itemRect: (20, 0, 40, 100),
                                  virtualTop: -10, virtualBottom: 300)
    tracking.update(outer)
    tracking.update(MenuTrackingState(menu: 0x2000, itemUnderMouse: 1))
    #expect(try tracking.state(of: nil).get().menu == 0x2000)
    #expect(try tracking.state(of: 0x1000).get() == outer)
    tracking.close(0x2000)
    #expect(try tracking.state(of: nil).get() == outer)
    tracking.close(0x1000)
    #expect(status(tracking.state(of: nil)) == MenuTracking.menuNotFound)
}
