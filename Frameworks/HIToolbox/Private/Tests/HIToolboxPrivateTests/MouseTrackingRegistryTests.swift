import Testing
import GraphiteCore
import Graphite2D
import GraphiteWindows
@testable import HIToolboxPrivate

// A mouse tracking region belongs to a window and has a reference, an ID
// and the program's value. It is disposed of when its last owner
// releases it, or with its window; the mouse entering or leaving one is
// told with its reference.
@Suite struct MouseTrackingRegistryTests {
    private let box = Region(rect: Rect(top: 10, left: 10, bottom: 50, right: 50))

    private func place(_ window: UInt) -> MouseTrackingRegistry.Geometry? {
        guard window == 1 || window == 2 else { return nil }
        let left = Int16(window) * 100
        let content = Region(rect: Rect(top: 100, left: left, bottom: 300, right: left + 90))
        return (Point(v: 100, h: left), content, content)
    }

    private func name(_ id: Int32, _ signature: GraphiteCore.FourCharCode = "test") -> MouseTrackingRegionID {
        MouseTrackingRegionID(signature: signature, id: id)
    }

    @Test func aRegionLastsWhileItHasAnOwner() {
        let registry = MouseTrackingRegistry()
        let entry = registry.create(window: 1, id: name(7), region: box, clip: nil, coordinates: .local, refCon: 99, target: nil)
        let reference = entry.reference
        #expect(registry.entry(at: reference) === entry && entry.refCon == 99 && entry.window == 1 && entry.region.id == name(7))
        #expect(entry.region.isEnabled && registry.regions(in: 1).count == 1)
        #expect(registry.entry(at: reference &+ 8) == nil && !registry.retain(0) && !registry.release(0))
        #expect(registry.retain(reference) && registry.release(reference) && registry.entry(at: reference) === entry)
        #expect(registry.release(reference) && registry.entry(at: reference) == nil && registry.regions(in: 1).isEmpty)
        #expect(!registry.release(reference))
    }

    @Test func aWindowsRegionsGoWithItOrByTheirSignature() {
        let registry = MouseTrackingRegistry()
        let mine = registry.create(window: 1, id: name(1), region: box, clip: nil, coordinates: .local, refCon: 0, target: nil)
        let kept = registry.create(window: 1, id: name(2), region: box, clip: nil, coordinates: .local, refCon: 0, target: nil)
        let other = registry.create(window: 1, id: name(1, "othr"), region: box, clip: nil, coordinates: .local, refCon: 0, target: nil)
        let elsewhere = registry.create(window: 2, id: name(1), region: box, clip: nil, coordinates: .local, refCon: 0, target: nil)
        registry.move(window: 1, signature: "test", dh: 5, dv: 0, clip: nil)
        registry.clip(window: 1, signature: "test", to: box)
        registry.setEnabled(false, window: 1, signature: "test")
        #expect(mine.region.region.bounds.left == 15 && mine.region.clip == box && !mine.region.isEnabled && !kept.region.isEnabled)
        #expect(other.region.region == box && other.region.isEnabled && elsewhere.region.region == box && elsewhere.region.isEnabled)
        #expect(registry.retain(kept.reference))
        registry.release(window: 1, signature: "test")
        #expect(registry.entry(at: mine.reference) == nil && registry.entry(at: kept.reference) === kept)
        #expect(registry.regions(in: 1).count == 2 && registry.regions(in: 2).count == 1)
        registry.removeAll(in: 1)
        #expect(registry.entry(at: kept.reference) == nil && registry.entry(at: other.reference) == nil)
        #expect(registry.regions(in: 1).isEmpty && registry.entry(at: elsewhere.reference) === elsewhere)
    }

    @Test func theMouseCrossesRegionsOfTheWindowItIsOver() {
        let registry = MouseTrackingRegistry()
        let first = registry.create(window: 1, id: name(1), region: box, clip: nil, coordinates: .local, refCon: 0, target: nil)
        let second = registry.create(window: 2, id: name(1), region: box, clip: nil, coordinates: .local, refCon: 0, target: nil)
        _ = registry.create(window: 3, id: name(1), region: box, clip: nil, coordinates: .local, refCon: 0, target: nil)
        func moved(_ v: Int16, _ h: Int16, over window: UInt?) -> [String] {
            registry.mouseMoved(to: Point(v: v, h: h), over: window, geometry: place)
                .map { "\($0.entered ? "in" : "out") \($0.entry.window)" }
        }
        // Window 1's region is at (110...150, 110...150) on the screen.
        #expect(moved(120, 120, over: 1) == ["in 1"] && first.region.containsMouse)
        #expect(moved(121, 121, over: 1).isEmpty)
        // The same place with another window over it: out.
        #expect(moved(121, 121, over: 2) == ["out 1"])
        #expect(moved(120, 220, over: 2) == ["in 2"] && second.region.containsMouse)
        // Over nothing; and a window whose place isn't known has the mouse in none.
        #expect(moved(120, 220, over: nil) == ["out 2"])
        #expect(moved(20, 20, over: 3).isEmpty)
    }
}
