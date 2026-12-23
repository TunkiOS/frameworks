import UIKit

/// Calls the clocks that go, each as often as it asks, with one timer.
@MainActor final class Keeper {
    static let shared = Keeper()

    private final class Entry {
        weak var clock: AnyObject?
        var next = 0.0
        init(_ clock: AnyObject) { self.clock = clock }
    }
    private var entries: [Entry] = []
    private var timer: Timer?

    func contains(_ clock: AnyObject) -> Bool { entries.contains { $0.clock === clock } }

    func add(_ clock: AnyObject) {
        guard !contains(clock) else { return }
        let entry = Entry(clock)
        entry.next = CACurrentMediaTime() + interval(clock)
        entries.append(entry)
        schedule()
    }

    func remove(_ clock: AnyObject) {
        entries.removeAll { $0.clock == nil || $0.clock === clock }
        schedule()
    }

    private func interval(_ clock: AnyObject) -> Double {
        max(clock.responds(to: #selector(MTUIAnalogClockView.updateInterval)) ? clock.updateInterval?() ?? 1 : 1, 1.0 / 60)
    }

    private func schedule() {
        timer?.invalidate()
        timer = nil
        guard let next = entries.map(\.next).min() else { return }
        let timer = Timer(timeInterval: max(next - CACurrentMediaTime(), 0.001), repeats: false) { _ in MainActor.assumeIsolated { Keeper.shared.tick() } }
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
    }

    private func tick() {
        let now = CACurrentMediaTime()
        entries.removeAll { $0.clock == nil }
        // A clock may stop itself or others.
        for entry in entries where entry.next <= now {
            guard let clock = entry.clock, contains(clock) else { continue }
            entry.next = now + interval(clock)
            if clock.responds(to: #selector(MTUIAnalogClockView.updateTime)) { clock.updateTime?() }
        }
        schedule()
    }
}
