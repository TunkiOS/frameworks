// The app's music player. Its queue lives here; the provider (Provider.swift)
// does the playing: the player hands it the queue's current entry as a
// catalog container (album, playlist or station) and forwards the transport
// commands. Without a provider nothing plays, the state stays stopped and
// starting a queue fails.
import Combine
import Foundation

/// Plays music items from a queue and reports how playback is going.
@available(iOS 15.0, tvOS 15.0, visionOS 1.0, macOS 14.0, *)
@available(watchOS, unavailable)
public class MusicPlayer {
    /// The player's playback state.
    public final let state: MusicPlayer.State

    let lock = NSLock()
    /// The queue in use; guarded by `lock`.
    var playerQueue: MusicPlayer.Queue
    /// Whether the provider was handed `playerQueue`'s current entry, so that
    /// `play()` resumes rather than starts; guarded by `lock`.
    var queueStarted = false

    init(queue: MusicPlayer.Queue) {
        state = State()
        playerQueue = queue
    }

    /// Whether the queue was handed to the provider and plays on `play()`
    /// without starting over.
    public var isPreparedToPlay: Bool {
        lock.withLock { queueStarted }
    }

    /// Prepares nothing: the provider loads a container when it starts it.
    public func prepareToPlay() async throws {}

    /// Starts the queue's current entry (its first, if none is current) when
    /// the queue is new or was stopped, and resumes playback otherwise.
    /// Throws when the entry cannot be played: it has no play parameters of
    /// an album, playlist or station, or the provider refuses it or is
    /// missing.
    public func play() async throws {
        let (queue, start) = lock.withLock { (playerQueue, !queueStarted) }
        guard start, let entry = queue.entryToStart else {
            Provider.send(.play)
            return
        }
        guard let parameters = entry.transientItem?.playParameters,
              let kind = Provider.ContainerKind(playParametersKind: parameters.kind) else {
            throw PlaybackRefused()
        }
        guard Provider.play(kind, identifier: parameters.id.rawValue) else { throw PlaybackRefused() }
        queue.makeCurrent(entry)
        lock.withLock {
            if playerQueue === queue { queueStarted = true }
        }
    }

    /// Pauses playback where it is.
    public func pause() {
        Provider.send(.pause)
    }

    /// Stops playback; the next `play()` starts the current entry again.
    public func stop() {
        Provider.send(.stop)
        lock.withLock { queueStarted = false }
    }

    /// How far playback is into the current entry, in seconds. Setting it has
    /// no effect: the provider cannot seek.
    public var playbackTime: TimeInterval {
        get { TimeInterval(Provider.position) / 1000 }
        set {}
    }

    /// Has no effect: the provider cannot seek.
    public func beginSeekingForward() {}

    /// Has no effect: the provider cannot seek.
    public func beginSeekingBackward() {}

    /// Has no effect: the provider cannot seek.
    public func endSeeking() {}

    /// Moves playback to the next entry of what is playing.
    public func skipToNextEntry() async throws {
        Provider.send(.skipToNext)
    }

    /// Has no effect: the provider cannot seek to the start of an entry.
    public func restartCurrentEntry() {}

    /// Moves playback to the previous entry of what is playing.
    public func skipToPreviousEntry() async throws {
        Provider.send(.skipToPrevious)
    }
}

/// The error `play()` throws when the queue's entry does not start.
struct PlaybackRefused: Error {}

extension Provider.ContainerKind {
    /// The container kind for an Apple Music API play parameters kind.
    init?(playParametersKind kind: String) {
        switch kind {
        case "album": self = .album
        case "playlist": self = .playlist
        case "radioStation", "station": self = .station
        default: return nil
        }
    }
}

@available(iOS 15.0, tvOS 15.0, visionOS 1.0, macOS 14.0, *)
@available(watchOS, unavailable)
extension MusicPlayer {
    /// An ordered list of entries to play, one of which is current.
    public class Queue: ObservableObject, ExpressibleByArrayLiteral {
        let lock = NSLock()
        /// The entries in order; guarded by `lock`.
        var queuedEntries: [Entry]
        /// The index of the current entry in `queuedEntries`; guarded by `lock`.
        var currentIndex: Int?
        let changes = PassthroughSubject<Void, Never>()

        /// Makes a queue of entries for the items, the given item current (or
        /// the first, when it is nil or not among them).
        required public init<S, PlayableMusicItemType>(for playableItems: S, startingAt startPlayableItem: S.Element? = nil)
        where S: Sequence, PlayableMusicItemType: PlayableMusicItem, PlayableMusicItemType == S.Element {
            let items = Array(playableItems)
            queuedEntries = items.map { Entry($0) }
            let start = startPlayableItem.flatMap { start in items.firstIndex { $0.id == start.id } }
            currentIndex = queuedEntries.isEmpty ? nil : (start ?? 0)
        }

        /// Makes a queue of the entries, the given entry current (or the
        /// first, when it is nil or not among them).
        required public init<S>(_ entries: S, startingAt startEntry: S.Element? = nil)
        where S: Sequence, S.Element == MusicPlayer.Queue.Entry {
            queuedEntries = Array(entries)
            let start = startEntry.flatMap { queuedEntries.firstIndex(of: $0) }
            currentIndex = queuedEntries.isEmpty ? nil : (start ?? 0)
        }

        /// Makes a queue of entries for the listed items, the first current.
        convenience required public init(arrayLiteral elements: any PlayableMusicItem...) {
            self.init(elements.map { Entry($0) })
        }

        /// The entry that is playing or plays next. Setting an entry that is
        /// not in the queue has no effect; setting nil leaves no entry current.
        public var currentEntry: MusicPlayer.Queue.Entry? {
            get {
                lock.withLock { currentIndex.map { queuedEntries[$0] } }
            }
            set {
                changes.send()
                lock.withLock {
                    guard let newValue else { currentIndex = nil; return }
                    if let index = queuedEntries.firstIndex(of: newValue) { currentIndex = index }
                }
            }
        }

        /// Adds entries for the items after the current entry or at the end.
        public func insert<S, PlayableMusicItemType>(_ playableItems: S, position: MusicPlayer.Queue.EntryInsertionPosition) async throws
        where S: Sequence, PlayableMusicItemType: PlayableMusicItem, PlayableMusicItemType == S.Element {
            add(playableItems.map { Entry($0) }, at: position)
        }

        /// Adds the entries after the current entry or at the end.
        public func insert<S>(_ entries: S, position: MusicPlayer.Queue.EntryInsertionPosition) async throws
        where S: Sequence, S.Element == MusicPlayer.Queue.Entry {
            add(Array(entries), at: position)
        }

        /// Adds an entry for the item after the current entry or at the end.
        public func insert<PlayableMusicItemType>(_ playableItem: PlayableMusicItemType, position: MusicPlayer.Queue.EntryInsertionPosition) async throws
        where PlayableMusicItemType: PlayableMusicItem {
            add([Entry(playableItem)], at: position)
        }

        /// Adds the entry after the current entry or at the end.
        public func insert(_ entry: MusicPlayer.Queue.Entry, position: MusicPlayer.Queue.EntryInsertionPosition) async throws {
            add([entry], at: position)
        }

        /// Publishes before the queue's entries or current entry change.
        public var objectWillChange: AnyPublisher<Void, Never> {
            changes.eraseToAnyPublisher()
        }

        /// The type of the queue's literal elements.
        public typealias ArrayLiteralElement = any PlayableMusicItem
        /// The type of the queue's change publisher.
        public typealias ObjectWillChangePublisher = AnyPublisher<Void, Never>

        private func add(_ entries: [Entry], at position: EntryInsertionPosition) {
            guard !entries.isEmpty else { return }
            changes.send()
            lock.withLock {
                switch position {
                case .tail:
                    queuedEntries.append(contentsOf: entries)
                case .afterCurrentEntry:
                    queuedEntries.insert(contentsOf: entries, at: currentIndex.map { $0 + 1 } ?? 0)
                }
                if currentIndex == nil { currentIndex = 0 }
            }
        }

        /// The entry `play()` starts: the current one, else the first.
        var entryToStart: Entry? {
            lock.withLock { currentIndex.map { queuedEntries[$0] } ?? queuedEntries.first }
        }

        /// Makes the entry current when it is in the queue.
        func makeCurrent(_ entry: Entry) {
            lock.withLock {
                if let index = queuedEntries.firstIndex(of: entry) { currentIndex = index }
            }
        }

        /// The entries and current index, read together.
        var contents: ([Entry], Int?) {
            lock.withLock { (queuedEntries, currentIndex) }
        }
    }
}

@available(iOS 15.0, tvOS 15.0, visionOS 1.0, macOS 14.0, *)
@available(watchOS, unavailable)
extension MusicPlayer.Queue: Equatable {
    /// Whether both hold the same entries with the same one current.
    public static func == (left: MusicPlayer.Queue, right: MusicPlayer.Queue) -> Bool {
        left === right || left.contents == right.contents
    }
}

@available(iOS 15.0, tvOS 15.0, visionOS 1.0, macOS 14.0, *)
@available(watchOS, unavailable)
extension MusicPlayer.Queue: Hashable {
    /// Hashes the entries and the current index.
    public func hash(into hasher: inout Hasher) {
        let (entries, current) = contents
        hasher.combine(entries)
        hasher.combine(current)
    }
}

@available(iOS 15.0, tvOS 15.0, visionOS 1.0, macOS 14.0, *)
@available(watchOS, unavailable)
extension MusicPlayer.Queue {
    /// Where `insert` puts new entries.
    public enum EntryInsertionPosition: Sendable {
        /// Right after the current entry, to play next.
        case afterCurrentEntry
        /// At the end of the queue.
        case tail
    }
}

@available(iOS 15.0, tvOS 15.0, visionOS 1.0, macOS 14.0, *)
@available(watchOS, unavailable)
extension MusicPlayer.Queue {
    /// One place in a queue: an item to play, optionally between two times.
    public struct Entry: Equatable, Hashable, Identifiable, CustomStringConvertible {
        private let playable: any PlayableMusicItem
        private let start: TimeInterval?
        private let end: TimeInterval?

        /// Makes an entry for the item, with a new unique identifier.
        public init(_ playableMusicItem: any PlayableMusicItem, startTime: TimeInterval? = nil, endTime: TimeInterval? = nil) {
            id = UUID().uuidString
            playable = playableMusicItem
            start = startTime
            end = endTime
        }

        /// The entry's identifier, unique to it.
        public let id: String

        /// The item the entry was made for.
        public var transientItem: (any PlayableMusicItem)? { playable }

        /// Whether the entry still holds the item it was made for, rather
        /// than one the player resolved; always true here.
        public var isTransient: Bool { true }

        /// Where playback of the item starts, in seconds; nil for its start.
        public var startTime: TimeInterval? { start }

        /// Where playback of the item ends, in seconds; nil for its end.
        public var endTime: TimeInterval? { end }

        /// The entry's identifier and item.
        public var description: String { "Entry(id: \"\(id)\", item: \(playable))" }

        /// Whether both are the same entry.
        public static func == (a: MusicPlayer.Queue.Entry, b: MusicPlayer.Queue.Entry) -> Bool { a.id == b.id }

        /// Hashes the identifier.
        public func hash(into hasher: inout Hasher) { hasher.combine(id) }
    }
}

@available(iOS 15.0, tvOS 15.0, visionOS 1.0, macOS 14.0, *)
@available(watchOS, unavailable)
extension MusicPlayer {
    /// What a player is doing.
    public enum PlaybackStatus: Equatable, Hashable, Sendable {
        /// Nothing is playing.
        case stopped
        /// An entry is playing.
        case playing
        /// Playback is paused.
        case paused
        /// Something else took the audio.
        case interrupted
        /// Playback moves forward quickly.
        case seekingForward
        /// Playback moves backward quickly.
        case seekingBackward
    }
}

@available(iOS 15.0, tvOS 15.0, visionOS 1.0, macOS 14.0, *)
@available(watchOS, unavailable)
extension MusicPlayer {
    /// How a player repeats.
    public enum RepeatMode: Sendable {
        /// No repeating.
        case none
        /// The current entry repeats.
        case one
        /// The whole queue repeats.
        case all
    }
}

@available(iOS 15.0, tvOS 15.0, visionOS 1.0, macOS 14.0, *)
@available(watchOS, unavailable)
extension MusicPlayer {
    /// How a player shuffles.
    public enum ShuffleMode: Sendable {
        /// Entries play in order.
        case off
        /// Songs play in random order.
        case songs
    }
}

@available(iOS 15.0, tvOS 15.0, visionOS 1.0, macOS 14.0, *)
@available(watchOS, unavailable)
extension MusicPlayer {
    /// A player's playback status and modes.
    public class State: ObservableObject {
        private let lock = NSLock()
        private var repeatValue: RepeatMode?
        private var shuffleValue: ShuffleMode?
        private let changes = PassthroughSubject<Void, Never>()

        init() {}

        /// What the provider reports: playing, paused or (otherwise, and with
        /// no provider) stopped.
        public var playbackStatus: MusicPlayer.PlaybackStatus {
            switch Provider.playbackState {
            case 1: return .playing
            case 2: return .paused
            default: return .stopped
            }
        }

        /// 1 while playing, 0 otherwise. Setting it has no effect: the
        /// provider plays at normal speed only.
        public var playbackRate: Float {
            get { playbackStatus == .playing ? 1 : 0 }
            set {}
        }

        /// The repeat mode the app chose, nil until it chooses one. The
        /// provider is not told: playback repeats as it decides.
        public var repeatMode: MusicPlayer.RepeatMode? {
            get { lock.withLock { repeatValue } }
            set {
                changes.send()
                lock.withLock { repeatValue = newValue }
            }
        }

        /// The shuffle mode the app chose, nil until it chooses one. The
        /// provider is not told: playback shuffles as it decides.
        public var shuffleMode: MusicPlayer.ShuffleMode? {
            get { lock.withLock { shuffleValue } }
            set {
                changes.send()
                lock.withLock { shuffleValue = newValue }
            }
        }

        /// Publishes before the repeat or shuffle mode changes.
        public var objectWillChange: AnyPublisher<Void, Never> {
            changes.eraseToAnyPublisher()
        }

        /// The type of the state's change publisher.
        public typealias ObjectWillChangePublisher = AnyPublisher<Void, Never>
    }
}

/// The app's own player of Apple Music: its queue and playback belong to the
/// app, not to the Music app.
@available(iOS 15.0, tvOS 15.0, visionOS 1.0, macOS 14.0, *)
@available(watchOS, unavailable)
public class ApplicationMusicPlayer: MusicPlayer {
    /// The app's player.
    public static let shared = ApplicationMusicPlayer()

    private init() {
        super.init(queue: ApplicationMusicPlayer.Queue([MusicPlayer.Queue.Entry]()))
    }

    /// The player's queue. Setting a queue makes the next `play()` start its
    /// current entry.
    public var queue: ApplicationMusicPlayer.Queue {
        get {
            lock.withLock { playerQueue as! ApplicationMusicPlayer.Queue }
        }
        set {
            lock.withLock {
                playerQueue = newValue
                queueStarted = false
            }
        }
    }
}

@available(iOS 15.0, tvOS 15.0, visionOS 1.0, macOS 14.0, *)
@available(watchOS, unavailable)
extension ApplicationMusicPlayer {
    /// The queue of the app's player.
    public class Queue: MusicPlayer.Queue {
        /// Makes a queue of entries for the items, the given item current (or
        /// the first, when it is nil or not among them).
        required public init<S, PlayableMusicItemType>(for playableItems: S, startingAt startPlayableItem: S.Element? = nil)
        where S: Sequence, PlayableMusicItemType: PlayableMusicItem, PlayableMusicItemType == S.Element {
            super.init(for: playableItems, startingAt: startPlayableItem)
        }

        /// Makes a queue of the entries, the given entry current (or the
        /// first, when it is nil or not among them).
        required public init<S>(_ entries: S, startingAt startEntry: S.Element? = nil)
        where S: Sequence, S.Element == MusicPlayer.Queue.Entry {
            super.init(entries, startingAt: startEntry)
        }

        /// Makes a queue of entries for the listed items, the first current.
        required public init(arrayLiteral elements: any PlayableMusicItem...) {
            super.init(elements.map { Entry($0) })
        }
    }
}
