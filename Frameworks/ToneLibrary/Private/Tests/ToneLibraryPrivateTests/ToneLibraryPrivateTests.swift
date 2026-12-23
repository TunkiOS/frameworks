import Foundation
import Testing
@testable import ToneLibraryPrivate

/// Some of the files that macOS 27.0 has.
private let files: Set<String> = Set([
    "Ringtones/Reflection-EncoreInfinitum.m4r", "Ringtones/Reflection.m4r", "Ringtones/Radial-EncoreInfinitum.m4r", "Ringtones/Radar.m4r",
    "AlertTones/ReceivedMessage.caf", "AlertTones/Modern/Note.m4r", "AlertTones/Modern/Chord.m4r", "AlertTones/Modern/Pulse.m4r",
    "AlertTones/Classic/Swoosh.m4r", "AlertTones/Classic/Chime.m4r", "AlertTones/Classic/Tri-Tone.m4r", "AlertTones/EncoreInfinitum/Droplet-EncoreInfinitum.caf",
].map { "/tones/" + $0 })
private let catalog = ToneCatalog(folder: "/tones") { files.contains($0) }
private let usual = "/tones/Ringtones/Reflection-EncoreInfinitum.m4r"

@Suite struct ToneCatalogTests {
    private func check(_ identifier: String?, _ isValid: Bool, _ name: String?, _ path: String?, line: Int = #line) {
        #expect(catalog.tone(identifier) == ToneCatalog.Tone(isValid: isValid, name: name, path: path), "line \(line)")
    }
    @Test func special() {
        check("<default>", true, "Reflection", usual)
        check("<none>", true, "None", usual)
        check("", false, nil, nil)
        check(nil, false, nil, nil)
        check("bogus", false, "bogus", "bogus")
        check("SYSTEM:Radar", false, "SYSTEM:Radar", "SYSTEM:Radar")
        check("itunes:ABC", false, "Reflection", usual)
    }
    @Test func ringtones() {
        check("system:Radar", true, "Radar", "/tones/Ringtones/Radar.m4r")
        check("system:Radial", true, "Radial", "/tones/Ringtones/Radial-EncoreInfinitum.m4r")
        check("system:Reflection", true, "Reflection", usual)
        check("system:Radial-EncoreInfinitum", true, "Radial-EncoreInfinitum", "/tones/Ringtones/Radial-EncoreInfinitum.m4r")
        check("system:Nope", false, "Nope", "/tones/Ringtones/Nope.m4r")
        #expect(!catalog.tone("system:../AlertTones/Modern/Note").isValid && !catalog.tone("system:").isValid)
    }
    @Test func alerts() {
        check("texttone:Note", true, "Note", "/tones/AlertTones/Modern/Note.m4r")
        check("texttone:Chime", true, "Chime", "/tones/AlertTones/Classic/Chime.m4r")
        check("texttone:Droplet", true, "Droplet", "/tones/AlertTones/EncoreInfinitum/Droplet-EncoreInfinitum.caf")
        check("texttone:Text-Message-Alert-In-Conversation", true, nil, "/tones/AlertTones/ReceivedMessage.caf")
        check("texttone:Nope", false, nil, usual)
        #expect(!catalog.tone("texttone:../Ringtones/Radar").isValid)
    }
    @Test func aliases() {
        check("texttone:Sent Mail", true, "Swoosh", "/tones/AlertTones/Classic/Swoosh.m4r")
        check("texttone:Reminder Alert", true, "Chord", "/tones/AlertTones/Modern/Chord.m4r")
        check("texttone:Tri-tone", true, "Tri-tone", "/tones/AlertTones/Classic/Tri-Tone.m4r")
        check("texttone:Photos Sharing Post", true, nil, usual)
        for name in ["Swoosh", "Chord", "Pulse", "Tri-Tone", "Droplet-EncoreInfinitum"] { check("texttone:" + name, false, nil, usual) }
    }
    @Test func lists() {
        let lists = ToneCatalog.ringtones(files: ["Reflection.m4r", "Tilt-EncoreInfinitum.m4r", "Radar.m4r", "Reflection-EncoreInfinitum.m4r", "Apex.m4r", "Info.plist"])
        #expect(lists.newer == ["Reflection", "Tilt"] && lists.older == ["Apex", "Radar"])
    }
}

@Suite struct AlertKindTests {
    @Test func kinds() {
        #expect(AlertKinds.name(0) == "TLAlertTypeNone" && AlertKinds.name(13) == "TLAlertTypeAlarm" && AlertKinds.name(29) == "TLAlertTypeSoundRecognition")
        #expect(AlertKinds.name(30) == "????" && AlertKinds.name(-1) == "????")
        #expect(AlertKinds.usualTone(0) == nil && AlertKinds.usualTone(1) == "<default>" && AlertKinds.usualTone(5) == "<none>")
        #expect(AlertKinds.usualTone(14) == "system:Radial" && AlertKinds.usualTone(28) == "system:Sencha" && AlertKinds.usualTone(30) == nil)
        #expect(AlertKinds.usualTone(18) == "<none>" && AlertKinds.currentTone(18) == "texttone:Note" && AlertKinds.currentTone(17) == "texttone:Rebound")
        #expect((-1...30).filter(AlertKinds.repeats) == [1, 13, 14, 28])
        #expect(AlertKinds.endingName(0) == "playedToEnd" && AlertKinds.endingName(5) == "failed" && AlertKinds.endingName(6) == "????")
    }
}

private final class FakePlayer: TonePlayer, @unchecked Sendable {
    var ended: (@Sendable () -> Void)?, starts = true, stops = 0, repeats = false, volume: Float = 0
    func start(repeats: Bool, volume: Float, ended: @escaping @Sendable () -> Void) -> Bool {
        (self.ended, self.repeats, self.volume) = (ended, repeats, volume)
        return starts
    }
    func stop() { stops += 1 }
}
private final class Endings: @unchecked Sendable { var all: [AlertEnding] = [] }

@Suite struct AlertPlaybackTests {
    private let queue = DispatchQueue(label: "test"), endings = Endings(), player = FakePlayer()

    private func play(_ playback: AlertPlayback, _ player: FakePlayer?, maximum: Double = 0) {
        let endings = endings
        playback.play(player, repeats: true, volume: 0.5, maximumDuration: maximum) { endings.all.append($0) }
    }
    private var heard: [AlertEnding] { queue.sync { endings.all } }

    @Test func toTheEnd() {
        let playback = AlertPlayback(queue: queue)
        play(playback, player)
        #expect(heard.isEmpty && player.repeats && player.volume == 0.5)
        player.ended?()
        player.ended?()
        playback.stop()
        #expect(heard == [.playedToEnd])
    }
    @Test func stopped() {
        let playback = AlertPlayback(queue: queue)
        playback.stop()
        play(playback, player)
        playback.stop()
        playback.stop()
        #expect(heard == [.stopped] && player.stops == 1)
    }
    @Test func again() {
        let playback = AlertPlayback(queue: queue), second = FakePlayer()
        play(playback, player)
        play(playback, second)
        // The first one's end has no say any more.
        player.ended?()
        #expect(heard == [.stopped] && second.stops == 0)
        second.ended?()
        #expect(heard == [.stopped, .playedToEnd])
    }
    @Test func nothingToHear() {
        let playback = AlertPlayback(queue: queue)
        play(playback, nil)
        player.starts = false
        play(playback, player)
        #expect(heard == [.playedToEnd, .failed])
    }
    @Test func limit() async throws {
        let playback = AlertPlayback(queue: queue)
        play(playback, player, maximum: 0.05)
        for _ in 0..<100 where heard.isEmpty { try await Task.sleep(for: .milliseconds(20)) }
        #expect(heard == [.reachedMaximumDuration] && player.stops == 1)
    }
    /// Apple's says so when an alert goes away while it plays.
    @Test func goesAway() {
        var playback: AlertPlayback? = AlertPlayback(queue: queue)
        play(playback!, player)
        playback = nil
        #expect(heard == [.systemInterruption] && player.stops == 1)
    }
}
