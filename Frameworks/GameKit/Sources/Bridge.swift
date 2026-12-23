import Foundation
import GameKitPrivate

// The functions of Values.h, in Foundation's types.

@_cdecl("GKPartyCodeCharacters")
func partyCodeCharacters() -> Unmanaged<AnyObject> { .passRetained(PartyCode.alphabet.map(String.init) as NSArray) }

@_cdecl("GKIsPartyCode")
func isPartyCode(_ text: NSString) -> Bool { PartyCode(text as String) != nil }

@_cdecl("GKNewPartyCode")
func newPartyCode() -> Unmanaged<AnyObject> {
    var generator = SystemRandomNumberGenerator()
    return .passRetained(PartyCode.random(using: &generator).text as NSString)
}

@_cdecl("GKMostPlayers")
func mostPlayers(_ kind: Int) -> Int { GameRules.mostPlayers(inMatchOfKind: kind) }

@_cdecl("GKRangeProblem")
func rangeProblem(_ range: NSRange) -> Unmanaged<AnyObject>? {
    GameRules.problem(ofLeaderboardRange: range.location, range.length).map { .passRetained($0 as NSString) }
}

@_cdecl("GKIsComplete")
func isComplete(_ percent: Double) -> Bool { GameRules.isComplete(percent: percent) }

@_cdecl("GKScopedIdentifier")
func scopedIdentifier(_ name: NSString, _ team: Bool) -> Unmanaged<AnyObject> {
    .passRetained(PlayerIdentity.identifier(for: name as String, in: team ? .team : .game) as NSString)
}

private final class Progress: NSObject, @unchecked Sendable {
    let lock = NSLock()
    var value = ActivityProgress()
}
private func change<Result>(_ progress: AnyObject, _ body: (inout ActivityProgress) -> Result) -> Result {
    let progress = progress as! Progress
    return progress.lock.withLock { body(&progress.value) }
}
private var now: Double { Date().timeIntervalSinceReferenceDate }

@_cdecl("GKNewProgress")
func newProgress() -> Unmanaged<AnyObject> { .passRetained(Progress()) }

@_cdecl("GKProgressState")
func progressState(_ progress: AnyObject) -> UInt { change(progress) { UInt($0.state.rawValue) } }

@_cdecl("GKStartProgress")
func startProgress(_ progress: AnyObject) { change(progress) { $0.start(at: now) } }

@_cdecl("GKPauseProgress")
func pauseProgress(_ progress: AnyObject) { change(progress) { $0.pause(at: now) } }

@_cdecl("GKResumeProgress")
func resumeProgress(_ progress: AnyObject) { change(progress) { $0.resume(at: now) } }

@_cdecl("GKEndProgress")
func endProgress(_ progress: AnyObject) -> Bool { change(progress) { $0.end(at: now) } }

@_cdecl("GKProgressDuration")
func progressDuration(_ progress: AnyObject) -> Double { change(progress) { $0.duration(at: now) } }

@_cdecl("GKProgressDate")
func progressDate(_ progress: AnyObject, _ which: Int) -> Unmanaged<AnyObject>? {
    change(progress) { which == 0 ? $0.started : which == 1 ? $0.resumed : $0.ended }
        .map { .passRetained(NSDate(timeIntervalSinceReferenceDate: $0)) }
}

@_cdecl("GKSetProgressScore")
func setProgressScore(_ progress: AnyObject, _ leaderboard: NSString, _ value: Int, _ context: UInt) {
    change(progress) { $0.setScore(.init(value: value, context: context), for: leaderboard as String) }
}

@_cdecl("GKGetProgressScore")
func getProgressScore(_ progress: AnyObject, _ leaderboard: NSString, _ value: UnsafeMutablePointer<Int>, _ context: UnsafeMutablePointer<UInt>) -> Bool {
    guard let score = change(progress, { $0.scores[leaderboard as String] }) else { return false }
    (value.pointee, context.pointee) = (score.value, score.context)
    return true
}

@_cdecl("GKRemoveProgressScore")
func removeProgressScore(_ progress: AnyObject, _ leaderboard: NSString) { change(progress) { $0.removeScore(for: leaderboard as String) } }

@_cdecl("GKProgressLeaderboards")
func progressLeaderboards(_ progress: AnyObject) -> Unmanaged<AnyObject> { .passRetained(change(progress) { Array($0.scores.keys) } as NSArray) }

@_cdecl("GKSetProgressPercent")
func setProgressPercent(_ progress: AnyObject, _ achievement: NSString, _ percent: Double) {
    change(progress) { $0.setProgress(percent, for: achievement as String) }
}

@_cdecl("GKRemoveProgressPercent")
func removeProgressPercent(_ progress: AnyObject, _ achievement: NSString) { change(progress) { $0.removeProgress(for: achievement as String) } }

@_cdecl("GKProgressPercents")
func progressPercents(_ progress: AnyObject) -> Unmanaged<AnyObject> { .passRetained(change(progress) { $0.achievements } as NSDictionary) }
