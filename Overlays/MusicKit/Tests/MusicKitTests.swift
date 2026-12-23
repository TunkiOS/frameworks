import Foundation
import Testing
@testable import MusicKit

// A stand-in provider: the contract's C functions, answering from these
// values and recording what the overlay asked of it.
nonisolated(unsafe) private var fakeStatus: Int32 = 0
nonisolated(unsafe) private var fakeCanPlay = false
nonisolated(unsafe) private var fakeRequestAnswer: Int32 = 3
nonisolated(unsafe) private var fakeAcceptsContainers = true
nonisolated(unsafe) private var fakePlayed: [(Int32, String)] = []
nonisolated(unsafe) private var fakeCommands: [String] = []
nonisolated(unsafe) private var fakeState: Int32 = 0
nonisolated(unsafe) private var fakePosition: Int64 = 0

private let fakeFunctions: [String: UnsafeMutableRawPointer] = {
    func address<F>(_ function: F) -> UnsafeMutableRawPointer { unsafeBitCast(function, to: UnsafeMutableRawPointer.self) }
    func command(_ name: String) -> UnsafeMutableRawPointer {
        switch name {
        case "play": return address({ fakeCommands.append("play") } as @convention(c) () -> Void)
        case "pause": return address({ fakeCommands.append("pause") } as @convention(c) () -> Void)
        case "stop": return address({ fakeCommands.append("stop") } as @convention(c) () -> Void)
        case "skip_to_next": return address({ fakeCommands.append("skip_to_next") } as @convention(c) () -> Void)
        default: return address({ fakeCommands.append("skip_to_previous") } as @convention(c) () -> Void)
        }
    }
    var functions: [String: UnsafeMutableRawPointer] = [
        "musickit_provider_authorization_status": address({ fakeStatus } as @convention(c) () -> Int32),
        "musickit_provider_can_play_catalog": address({ fakeCanPlay } as @convention(c) () -> Bool),
        "musickit_provider_request_authorization": address({ done, context in
            // Answer later, on another thread, as a sign-in would.
            let answer = fakeRequestAnswer
            let context = context.map { UInt(bitPattern: $0) }
            DispatchQueue.global().async {
                fakeStatus = answer
                done?(answer, context.flatMap { UnsafeMutableRawPointer(bitPattern: $0) })
            }
        } as @convention(c) (Provider.Completion?, UnsafeMutableRawPointer?) -> Void),
        "musickit_provider_play_container": address({ kind, identifier in
            guard fakeAcceptsContainers else { return false }
            fakePlayed.append((kind, String(cString: identifier)))
            fakeState = 1
            return true
        } as @convention(c) (Int32, UnsafePointer<CChar>) -> Bool),
        "musickit_provider_playback_state": address({ fakeState } as @convention(c) () -> Int32),
        "musickit_provider_position": address({ fakePosition } as @convention(c) () -> Int64),
    ]
    for name in ["play", "pause", "stop", "skip_to_next", "skip_to_previous"] {
        functions["musickit_provider_" + name] = command(name)
    }
    return functions
}()

private func installFakeProvider() {
    fakeStatus = 0
    fakeCanPlay = false
    fakeRequestAnswer = 3
    fakeAcceptsContainers = true
    fakePlayed = []
    fakeCommands = []
    fakeState = 0
    fakePosition = 0
    Provider.lookup = { fakeFunctions[$0] }
}

private func removeProvider() {
    Provider.lookup = { _ in nil }
}

private func album(_ id: String) -> Album { Album(id: MusicItemID(id)) }

// Everything that swaps the provider runs in this one serialized suite.
@Suite(.serialized) struct ProviderTests {
    @Test func noProviderDeniesAndStaysStopped() async throws {
        removeProvider()
        #expect(MusicAuthorization.currentStatus == .denied)
        #expect(await MusicAuthorization.request() == .denied)

        let subscription = try await MusicSubscription.current
        #expect(!subscription.canPlayCatalogContent)
        #expect(!subscription.canBecomeSubscriber)
        #expect(!subscription.hasCloudLibraryEnabled)

        let player = ApplicationMusicPlayer.shared
        #expect(player.state.playbackStatus == .stopped)
        #expect(player.playbackTime == 0)
        player.queue = [album("1440857781")]
        await #expect(throws: (any Error).self) { try await player.play() }
        #expect(!player.isPreparedToPlay)
        #expect(player.state.playbackStatus == .stopped)
    }

    @Test func statusNumbers() {
        #expect(MusicAuthorization.Status(providerValue: 0) == .notDetermined)
        #expect(MusicAuthorization.Status(providerValue: 1) == .denied)
        #expect(MusicAuthorization.Status(providerValue: 2) == .restricted)
        #expect(MusicAuthorization.Status(providerValue: 3) == .authorized)
        #expect(MusicAuthorization.Status(providerValue: 4) == .denied)
        #expect(MusicAuthorization.Status(providerValue: -1) == .denied)
        #expect(MusicAuthorization.Status(providerValue: nil) == .denied)
    }

    @Test func providerAnswersAuthorization() async {
        installFakeProvider()
        defer { removeProvider() }
        #expect(MusicAuthorization.currentStatus == .notDetermined)
        fakeRequestAnswer = 3
        #expect(await MusicAuthorization.request() == .authorized)
        #expect(MusicAuthorization.currentStatus == .authorized)
        fakeRequestAnswer = 2
        #expect(await MusicAuthorization.request() == .restricted)
    }

    @Test func subscriptionFollowsProvider() async throws {
        installFakeProvider()
        defer { removeProvider() }

        // Not authorized: nothing, even if the catalog would play.
        fakeStatus = 1
        fakeCanPlay = true
        var subscription = try await MusicSubscription.current
        #expect(!subscription.canPlayCatalogContent && !subscription.canBecomeSubscriber)

        fakeStatus = 3
        subscription = try await MusicSubscription.current
        #expect(subscription.canPlayCatalogContent && !subscription.canBecomeSubscriber)

        fakeCanPlay = false
        subscription = try await MusicSubscription.current
        #expect(!subscription.canPlayCatalogContent && subscription.canBecomeSubscriber)
        #expect(!subscription.hasCloudLibraryEnabled)
    }

    @Test func playerStartsContainersAndForwardsCommands() async throws {
        installFakeProvider()
        defer { removeProvider() }
        let player = ApplicationMusicPlayer.shared

        player.queue = [Playlist(id: "pl.u-123"), album("1440857781")]
        try await player.play()
        #expect(fakePlayed.count == 1)
        #expect(fakePlayed.first?.0 == 2)
        #expect(fakePlayed.first?.1 == "pl.u-123")
        #expect(player.isPreparedToPlay)
        #expect(player.state.playbackStatus == .playing)
        #expect(player.state.playbackRate == 1)

        // A started queue resumes instead of starting again.
        fakeState = 2
        #expect(player.state.playbackStatus == .paused)
        try await player.play()
        #expect(fakePlayed.count == 1)
        #expect(fakeCommands == ["play"])

        fakePosition = 61_500
        #expect(player.playbackTime == 61.5)

        player.pause()
        try await player.skipToNextEntry()
        try await player.skipToPreviousEntry()
        player.stop()
        #expect(fakeCommands == ["play", "pause", "skip_to_next", "skip_to_previous", "stop"])

        // After stop the current entry starts over.
        try await player.play()
        #expect(fakePlayed.count == 2)
        #expect(fakePlayed.last?.1 == "pl.u-123")

        // A new queue starts from its current entry.
        let station = Station(id: "ra.985484166")
        let first = album("1")
        player.queue = ApplicationMusicPlayer.Queue(for: [first, album("2")], startingAt: album("2"))
        try await player.play()
        #expect(fakePlayed.last?.0 == 1)
        #expect(fakePlayed.last?.1 == "2")
        player.queue = [station]
        try await player.play()
        #expect(fakePlayed.last?.0 == 3)
        #expect(fakePlayed.last?.1 == "ra.985484166")

        // Refused by the provider: play throws and the queue is not started.
        fakeAcceptsContainers = false
        player.queue = [album("3")]
        await #expect(throws: (any Error).self) { try await player.play() }
        #expect(!player.isPreparedToPlay)

        // The provider's other states read as stopped.
        fakeState = 9
        #expect(player.state.playbackStatus == .stopped)
        #expect(player.state.playbackRate == 0)
    }

    @Test func decodedPlayParametersChooseTheContainer() async throws {
        installFakeProvider()
        defer { removeProvider() }
        let json = Data(#"{"id":"1440857781","type":"albums","attributes":{"playParams":{"id":"l.abc","kind":"album"}}}"#.utf8)
        let decoded = try JSONDecoder().decode(Album.self, from: json)
        let player = ApplicationMusicPlayer.shared
        player.queue = [decoded]
        try await player.play()
        #expect(fakePlayed.last?.0 == 1)
        #expect(fakePlayed.last?.1 == "l.abc")
    }
}

@Suite struct ItemTests {
    @Test func identifiers() throws {
        let literal: MusicItemID = "123"
        #expect(literal == MusicItemID("123"))
        #expect(MusicItemID(rawValue: "123") == literal)
        #expect(literal.description == "123")
        let data = try JSONEncoder().encode(literal)
        #expect(String(decoding: data, as: UTF8.self) == #""123""#)
        #expect(try JSONDecoder().decode(MusicItemID.self, from: data) == literal)
    }

    @Test func itemsDecodeFromCatalogResources() throws {
        let playlist = try JSONDecoder().decode(Playlist.self, from: Data(#"{"id":"pl.1","type":"playlists"}"#.utf8))
        #expect(playlist.id == "pl.1")
        #expect(playlist.playParameters == PlayParameters(id: "pl.1", kind: "playlist"))
        let station = try JSONDecoder().decode(Station.self, from: Data(#"{"id":"ra.1"}"#.utf8))
        #expect(station.playParameters == PlayParameters(id: "ra.1", kind: "radioStation"))
        #expect(throws: (any Error).self) { try JSONDecoder().decode(Album.self, from: Data(#"{"type":"albums"}"#.utf8)) }
    }

    @Test func itemsRoundTrip() throws {
        let json = Data(#"{"id":"1","type":"albums","attributes":{"playParams":{"id":"1","kind":"album"}}}"#.utf8)
        let original = try JSONDecoder().decode(Album.self, from: json)
        let copy = try JSONDecoder().decode(Album.self, from: JSONEncoder().encode(original))
        #expect(copy == original)
        #expect(copy.playParameters == original.playParameters)
        #expect(original.description == #"Album(id: "1")"#)
    }

    @Test func queueOrderAndCurrentEntry() async throws {
        let queue = MusicPlayer.Queue(for: [album("a"), album("b")], startingAt: album("b"))
        #expect(queue.currentEntry?.transientItem?.id == "b")

        try await queue.insert(album("c"), position: .afterCurrentEntry)
        try await queue.insert([album("d")], position: .tail)
        #expect(queue.contents.0.map { $0.transientItem!.id.rawValue } == ["a", "b", "c", "d"])
        #expect(queue.currentEntry?.transientItem?.id == "b")

        let first = queue.contents.0[0]
        queue.currentEntry = first
        #expect(queue.currentEntry == first)
        queue.currentEntry = MusicPlayer.Queue.Entry(album("x"))
        #expect(queue.currentEntry == first)
        queue.currentEntry = nil
        #expect(queue.currentEntry == nil)

        let empty: MusicPlayer.Queue = []
        #expect(empty.currentEntry == nil)
        try await empty.insert(album("e"), position: .afterCurrentEntry)
        #expect(empty.currentEntry?.transientItem?.id == "e")
    }

    @Test func entries() {
        let a = MusicPlayer.Queue.Entry(album("a"), startTime: 5, endTime: 10)
        let b = MusicPlayer.Queue.Entry(album("a"))
        #expect(a != b)
        #expect(a == a)
        #expect(a.startTime == 5 && a.endTime == 10)
        #expect(b.startTime == nil && b.endTime == nil)
        #expect(a.isTransient)
    }
}
