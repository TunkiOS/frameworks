/// One of a live updater's updates.
public struct LiveUpdate: Equatable, Sendable {
    public var fix: Fix?
    public var diagnostics: Diagnostics
}

/// Every position found, from when it is made until it is ended, and why there is none.
public final class LiveUpdates: @unchecked Sendable {
    private let service: LocationService
    private var number: Int?
    private var handler: ((LiveUpdate) -> Void)?
    private var isPaused = false

    /// Makes one whose handler is called on the service's queue.
    public init(service: LocationService, handler: @escaping (LiveUpdate) -> Void) {
        (self.service, self.handler) = (service, handler)
        service.sync {
            let number = service.addObserver { [weak self] in self?.receive($0) }
            self.number = number
            service.startUpdates(for: number, accuracy: 0)
        }
        // After it is made, so the first update finds a complete updater.
        service.queue.async { [weak self] in self?.report() }
    }

    deinit { if let number { service.removeObserver(number) } }

    public func pause() { service.sync { isPaused = true } }

    /// Continues after a pause, with where things are now.
    public func resume() {
        service.sync {
            guard isPaused else { return }
            isPaused = false
            report()
        }
    }

    /// Ends the updates for good.
    public func invalidate() {
        service.sync {
            handler = nil
            if let number { service.removeObserver(number) }
            number = nil
        }
    }

    private func report() {
        if let fix = service.lastFix {
            send(LiveUpdate(fix: fix, diagnostics: []))
        } else {
            send(LiveUpdate(fix: nil, diagnostics: service.diagnostics.union(.locationUnavailable)))
        }
    }

    private func receive(_ event: LocationEvent) {
        switch event {
        case .authorization(let authorization): if !authorization.isAllowed { report() }
        case .fix(let fix): send(LiveUpdate(fix: fix, diagnostics: []))
        case .failure: send(LiveUpdate(fix: nil, diagnostics: .locationUnavailable))
        }
    }

    private func send(_ update: LiveUpdate) { if !isPaused { handler?(update) } }
}
