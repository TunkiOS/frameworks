import CoreFoundation
import Dispatch

/// What keeps time for animations that are running on layers: it holds the
/// things that have any, and on the main queue tells their animations'
/// delegates when they begin and end, removing those that are done. It
/// sleeps until the next begin or end, so a thing whose animations never
/// end costs nothing once they have begun.
public enum AnimationClock {
    /// A thing with animations, known by identity, and how to ask it about them.
    private struct Client {
        let object: AnyObject
        let hasAnimations: () -> Bool
        /// Handles every event that is due; the time of the next one, if any.
        let run: () -> CFTimeInterval?
    }

    nonisolated(unsafe) private static var clients: [Client] = []
    nonisolated(unsafe) private static var pending: DispatchWorkItem?
    nonisolated(unsafe) private static var queued = false
    nonisolated(unsafe) private static var now: () -> CFTimeInterval = { 0 }

    /// Starts keeping time for a thing that has just had an animation added.
    /// The first events are handled on the main queue's next turn, not
    /// during the call that added the animation. `now` reads the media time.
    /// `hasAnimations` says whether any is left; `run` handles the events that are due and returns the time of the next.
    public static func track(_ object: AnyObject, now: @escaping () -> CFTimeInterval,
                             hasAnimations: @escaping () -> Bool, run: @escaping () -> CFTimeInterval?) {
        self.now = now
        if !clients.contains(where: { $0.object === object }) {
            clients.append(Client(object: object, hasAnimations: hasAnimations, run: run))
        }
        guard !queued else { return }
        queued = true
        DispatchQueue.main.async {
            queued = false
            tick()
        }
    }

    /// Handles every event that is due, then waits for the next one.
    public static func tick() {
        pending?.cancel()
        pending = nil
        var next: CFTimeInterval?
        for client in clients {
            if let time = client.run(), next.map({ time < $0 }) ?? true { next = time }
        }
        clients.removeAll { !$0.hasAnimations() }
        guard let next else { return }
        let work = DispatchWorkItem { tick() }
        pending = work
        DispatchQueue.main.asyncAfter(deadline: .now() + max(next - now(), 0), execute: work)
    }
}
