import Testing
import GameKitPrivate

@Test(arguments: ["2345-6789", "23-23", "PP-PP", "222-222", "22222-22222", "222222-222222", "00-11", "C2-F3"])
func partyCodes(_ text: String) { #expect(PartyCode(text)?.text == text) }

@Test(arguments: ["", "2", "22", "2222", "2-2", "22-2222", "2222222-2222222", "2222-2222-2222", "22-22-", "-22-22", "22--22", "22_22",
                  "cc-cc", "AB-CD", "WXYZ-2345", "A2-B3", "AB CD"])
func otherText(_ text: String) { #expect(PartyCode(text) == nil) }

@Test func newPartyCodes() {
    var generator = SystemRandomNumberGenerator()
    let codes = (0..<50).map { _ in PartyCode.random(using: &generator).text }
    #expect(codes.allSatisfy { PartyCode($0) != nil && $0.count == 9 })
    #expect(Set(codes).count > 40)
}

@Test func activityClock() {
    var activity = ActivityProgress()
    #expect(activity.state == .initialized && activity.duration(at: 50) == 0)
    activity.pause(at: 1)
    activity.resume(at: 1)
    let endedEarly = activity.end(at: 1)
    #expect(!endedEarly && activity.state == .initialized)
    activity.start(at: 10)
    activity.start(at: 12)
    #expect(activity.started == 10 && activity.duration(at: 15) == 5)
    activity.pause(at: 20)
    #expect(activity.state == .paused && activity.duration(at: 99) == 10)
    activity.resume(at: 30)
    #expect(activity.resumed == 30 && activity.duration(at: 33) == 13)
    let ended = activity.end(at: 35)
    #expect(ended)
    let endedAgain = activity.end(at: 40)
    #expect(!endedAgain && activity.ended == 35 && activity.duration(at: 90) == 15 && activity.state.rawValue == 4)
}

@Test func activityWithoutAResume() {
    var activity = ActivityProgress()
    activity.start(at: 0)
    activity.pause(at: 4)
    let ended = activity.end(at: 9)
    #expect(ended)
    #expect(activity.duration(at: 20) == 4)
}

@Test func activityScores() {
    var activity = ActivityProgress()
    activity.setScore(.init(value: 5, context: 1), for: "best")
    activity.setScore(.init(value: 3, context: 2), for: "best")
    activity.setScore(.init(value: 9, context: 0), for: "other")
    activity.removeScore(for: "other")
    #expect(activity.scores == ["best": .init(value: 3, context: 2)])
    activity.setProgress(150, for: "a")
    activity.setProgress(-1, for: "b")
    activity.setProgress(30, for: "c")
    activity.removeProgress(for: "c")
    #expect(activity.achievements == ["a": 100, "b": 0])
}

@Test func limits() {
    #expect((0...3).map(GameRules.mostPlayers(inMatchOfKind:)) == [16, 16, 16, 0])
    #expect(GameRules.problem(ofLeaderboardRange: 1, 100) == nil)
    #expect(GameRules.problem(ofLeaderboardRange: 0, 5) == "Leaderboard range {0,5} must have a location >= 1 and a range <= 100")
    #expect(GameRules.problem(ofLeaderboardRange: 1, 101) != nil)
    #expect(GameRules.isComplete(percent: 100) && !GameRules.isComplete(percent: 99.9))
}

@Test func identifiers() {
    let game = PlayerIdentity.identifier(for: "guest", in: .game)
    #expect(game.count == 64 && game.allSatisfy(\.isHexDigit))
    #expect(game == PlayerIdentity.identifier(for: "guest", in: .game))
    #expect(Set([game, PlayerIdentity.identifier(for: "guest", in: .team), PlayerIdentity.identifier(for: "other", in: .game)]).count == 3)
}
