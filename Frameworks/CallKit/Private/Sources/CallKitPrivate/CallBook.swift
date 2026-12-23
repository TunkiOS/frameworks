import Foundation

/// A call as observers see it.
public struct CallState: Equatable, Sendable {
    public let identifier: UUID
    public internal(set) var isOutgoing: Bool, isOnHold = false, hasConnected = false, hasEnded = false
}

/// What an action asks of a call.
@frozen public enum CallRequest: Equatable, Sendable {
    case start, answer, end, hold(Bool)
    /// Puts the call in the group of another, or for nil in one of its own.
    case group(UUID?)
    /// Something that doesn't change what observers see, such as muting.
    case other
}

/// Why a transaction isn't done, with the values of CXErrorCodeRequestTransactionError.
@frozen public enum RequestFailure: Int, Error, Sendable {
    case unknown, notEntitled, noProvider, empty, unknownCall, callExists, invalidAction, tooManyGroups
}

/// The calls of a program. It has no lock of its own.
public struct CallBook: Sendable {
    private var states: [CallState] = []
    /// The name of each call's group.
    private var groups: [UUID: UUID] = [:]

    public init() {}

    /// The calls that haven't ended, from the oldest.
    public var calls: [CallState] { states }

    private func index(_ call: UUID) -> Int? { states.firstIndex { $0.identifier == call } }

    /// Why the requests can't be done one after the other, or nil if they can. The calls that they start are then there.
    public mutating func begin(_ requests: [(call: UUID, request: CallRequest)], maximumGroups: Int) -> RequestFailure? {
        guard !requests.isEmpty else { return .empty }
        var book = self
        for (call, request) in requests {
            if request == .start {
                guard book.index(call) == nil else { return .callExists }
                book.states.append(CallState(identifier: call, isOutgoing: true))
                book.groups[call] = UUID()
            } else {
                guard book.index(call) != nil else { return .unknownCall }
            }
            if case .group(let other?) = request {
                guard book.index(other) != nil else { return .unknownCall }
                guard other != call else { return .invalidAction }
                book.join(call, other)
            }
            if case .end = request { book.remove(call) }
        }
        // A call that is to take another's place may be started before that one ends.
        guard Set(book.groups.values).count <= max(maximumGroups, 1) else { return .tooManyGroups }
        for (call, request) in requests where request == .start {
            states.append(CallState(identifier: call, isOutgoing: true))
            groups[call] = UUID()
        }
        return nil
    }

    private mutating func join(_ call: UUID, _ other: UUID?) { groups[call] = other.flatMap { groups[$0] } ?? UUID() }

    private mutating func remove(_ call: UUID) {
        states.removeAll { $0.identifier == call }
        groups[call] = nil
    }

    private mutating func change(_ call: UUID, _ body: (inout CallState) -> Void) -> CallState? {
        guard let index = index(call) else { return nil }
        let old = states[index]
        body(&states[index])
        return states[index] == old ? nil : states[index]
    }

    /// Does a request that a provider fulfilled, or gives up one that failed: a call that couldn't be started has ended. It is
    /// the call as it is now if observers see a change.
    public mutating func finish(_ call: UUID, _ request: CallRequest, isFulfilled: Bool) -> CallState? {
        guard isFulfilled else { return request == .start ? end(call) : nil }
        switch request {
        case .answer: return change(call) { $0.hasConnected = true }
        case .end: return end(call)
        case .hold(let isOnHold): return change(call) { $0.isOnHold = isOnHold }
        case .group(let other):
            if index(call) != nil { join(call, other) }
            return nil
        case .start, .other: return nil
        }
    }

    public mutating func connect(_ call: UUID) -> CallState? { change(call) { $0.hasConnected = true } }

    /// The call as it was when it ended.
    public mutating func end(_ call: UUID) -> CallState? {
        let ended = change(call) { $0.hasEnded = true }
        remove(call)
        return ended
    }
}
