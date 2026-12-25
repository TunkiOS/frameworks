// The program's mouse tracking regions: each window's are a
// GraphiteWindows list, and each region has a reference, the address of
// its entry here, with what Carbon keeps beside it.

import Foundation
import GraphiteCore
import Graphite2D
import GraphiteWindows

/// One mouse tracking region as a MouseTrackingRef names it.
public final class MouseTrackingEntry {
    public let region: MouseTrackingRegion
    /// The address of the window it is in.
    public let window: UInt
    /// The program's own value for it.
    public let refCon: UInt
    /// The target told of the mouse; none for the window's.
    public let target: EventDispatchTarget?

    fileprivate init(region: MouseTrackingRegion, window: UInt, refCon: UInt, target: EventDispatchTarget?) {
        self.region = region
        self.window = window
        self.refCon = refCon
        self.target = target
    }

    /// The reference: the entry's address.
    public var reference: UInt { UInt(bitPattern: Unmanaged.passUnretained(self).toOpaque()) }
}

/// Every window's mouse tracking regions.
public final class MouseTrackingRegistry: @unchecked Sendable {
    /// The program's own.
    public static let shared = MouseTrackingRegistry()

    /// Where a window is: its content's corner, and its content and
    /// structure regions, on the screen.
    public typealias Geometry = (contentOrigin: Point, content: Region, structure: Region)

    private let lock = NSLock()
    private var lists: [UInt: MouseTrackingRegionList] = [:]
    private var entries: [UInt: MouseTrackingEntry] = [:]

    public init() {}

    /// CreateMouseTrackingRegion: a region in a window, enabled, with one
    /// owner.
    public func create(window: UInt, id: MouseTrackingRegionID, region: Region, clip: Region?,
                       coordinates: MouseTrackingRegion.Coordinates, refCon: UInt, target: EventDispatchTarget?) -> MouseTrackingEntry {
        let made = MouseTrackingRegion(id: id, region: region, clip: clip, coordinates: coordinates)
        let entry = MouseTrackingEntry(region: made, window: window, refCon: refCon, target: target)
        lock.lock()
        defer { lock.unlock() }
        lists[window, default: MouseTrackingRegionList()].add(made)
        entries[entry.reference] = entry
        return entry
    }

    /// The region a reference names, while it lasts.
    public func entry(at reference: UInt) -> MouseTrackingEntry? {
        lock.lock()
        defer { lock.unlock() }
        return entries[reference]
    }

    /// RetainMouseTrackingRegion. False for no region.
    public func retain(_ reference: UInt) -> Bool {
        lock.lock()
        defer { lock.unlock() }
        guard let entry = entries[reference], let list = lists[entry.window] else { return false }
        list.retain(entry.region)
        return true
    }

    /// ReleaseMouseTrackingRegion: the region goes with its last owner.
    /// False for no region.
    public func release(_ reference: UInt) -> Bool {
        lock.lock()
        defer { lock.unlock() }
        guard let entry = entries[reference] else { return false }
        if lists[entry.window]?.release(entry.region) != false { forget([entry.region], in: entry.window) }
        return true
    }

    /// Called with the lock held: the entries of regions that left a window.
    private func forget(_ regions: [MouseTrackingRegion], in window: UInt) {
        entries = entries.filter { _, entry in !regions.contains { $0 === entry.region } }
        if lists[window]?.regions.isEmpty == true { lists[window] = nil }
    }

    /// ClipWindowMouseTrackingRegions.
    public func clip(window: UInt, signature: GraphiteCore.FourCharCode, to clip: Region?) {
        lock.lock()
        defer { lock.unlock() }
        lists[window]?.clip(signature: signature, to: clip)
    }

    /// MoveWindowMouseTrackingRegions.
    public func move(window: UInt, signature: GraphiteCore.FourCharCode, dh: Int16, dv: Int16, clip: Region?) {
        lock.lock()
        defer { lock.unlock() }
        lists[window]?.move(signature: signature, dh: dh, dv: dv, clip: clip)
    }

    /// SetWindowMouseTrackingRegionsEnabled.
    public func setEnabled(_ enabled: Bool, window: UInt, signature: GraphiteCore.FourCharCode) {
        lock.lock()
        defer { lock.unlock() }
        lists[window]?.setEnabled(enabled, signature: signature)
    }

    /// ReleaseWindowMouseTrackingRegions.
    public func release(window: UInt, signature: GraphiteCore.FourCharCode) {
        lock.lock()
        defer { lock.unlock() }
        guard let gone = lists[window]?.release(signature: signature) else { return }
        forget(gone, in: window)
    }

    /// A window is gone, and its regions with it.
    public func removeAll(in window: UInt) {
        lock.lock()
        defer { lock.unlock() }
        lists[window] = nil
        entries = entries.filter { $0.value.window != window }
    }

    /// The regions a window has, in the order they were made.
    public func regions(in window: UInt) -> [MouseTrackingRegion] {
        lock.lock()
        defer { lock.unlock() }
        return lists[window]?.regions ?? []
    }

    /// The mouse is at a point of the screen, over a window or none: the
    /// regions it left and those it came into, in every window that has
    /// any, with whether each was entered. A window whose place isn't
    /// known has the mouse in none of its regions.
    public func mouseMoved(to point: Point, over window: UInt?, geometry: (UInt) -> Geometry?) -> [(entry: MouseTrackingEntry, entered: Bool)] {
        lock.lock()
        defer { lock.unlock() }
        var result: [(entry: MouseTrackingEntry, entered: Bool)] = []
        for (address, list) in lists.sorted(by: { $0.key < $1.key }) {
            let place = geometry(address)
            let crossings = list.mouseMoved(to: point, isOverWindow: place != nil && address == window,
                                            contentOrigin: place?.contentOrigin ?? Point(v: 0, h: 0),
                                            content: place?.content ?? Region(), structure: place?.structure ?? Region())
            for crossing in crossings {
                guard let entry = entries.values.first(where: { $0.region === crossing.region }) else { continue }
                result.append((entry, crossing.entered))
            }
        }
        return result
    }
}
