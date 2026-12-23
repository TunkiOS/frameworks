import AppKit
import GameKit

// Checks GameKit as a program sees it, with nobody signed in to Game Center.

func wait(_ what: String, until condition: () -> Bool) {
    let limit = Date(timeIntervalSinceNow: 5)
    while !condition(), Date() < limit { RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.01)) }
    precondition(condition(), what)
}
func archived<T: NSObject & NSSecureCoding>(_ value: T) -> T {
    let data = try! NSKeyedArchiver.archivedData(withRootObject: value, requiringSecureCoding: true)
    return try! NSKeyedUnarchiver.unarchivedObject(ofClass: T.self, from: data)!
}
func isUnauthenticated(_ error: Error?) -> Bool { (error as? GKError)?.code == .notAuthenticated }

func testConstants() {
    precondition(GKErrorDomain == "GKErrorDomain" && GKPlayerIDNoLongerAvailable == "playerID is no longer available")
    precondition(GKTurnTimeoutDefault == 604800 && GKExchangeTimeoutNone == 0)
    precondition(Notification.Name.GKPlayerAuthenticationDidChangeNotificationName.rawValue == "GKPlayerAuthenticationDidChangeNotificationName")
}

func testLocalPlayer() {
    let player = GKLocalPlayer.local
    precondition(player === GKLocalPlayer.local)
    precondition(!player.isAuthenticated && !player.isUnderage && player.isMultiplayerGamingRestricted)
    var calls = 0, before = true
    player.authenticateHandler = { controller, error in
        precondition(controller == nil && (error as? GKError)?.code == .cancelled && !before && Thread.isMainThread)
        calls += 1
    }
    before = false
    wait("authentication") { calls == 1 }
    precondition(player.authenticateHandler != nil)
    var status: GKFriendsAuthorizationStatus?
    player.loadFriendsAuthorizationStatus { status = $0; precondition(isUnauthenticated($1)) }
    var saved = false
    player.fetchSavedGames { games, error in saved = games == nil && isUnauthenticated(error) }
    wait("friends and saved games") { status == .notDetermined && saved }
}

func testGuests() {
    let guest = GKPlayer.anonymousGuestPlayer(withIdentifier: "g")
    precondition(guest.guestIdentifier == "g" && guest.alias.hasPrefix("Guest of ") && guest.displayName == guest.alias)
    precondition(guest == GKPlayer.anonymousGuestPlayer(withIdentifier: "g") && guest != GKPlayer.anonymousGuestPlayer(withIdentifier: "h"))
    precondition(guest.gamePlayerID.count == 64 && guest.gamePlayerID != guest.teamPlayerID)
    precondition(!guest.isInvitable && !guest.scopedIDsArePersistent())
}

func testAchievements() {
    let achievement = GKAchievement(identifier: "id", player: .anonymousGuestPlayer(withIdentifier: "g"))
    precondition(achievement.percentComplete == 0 && !achievement.isCompleted && achievement.showsCompletionBanner)
    precondition(abs(achievement.lastReportedDate.timeIntervalSinceNow) < 60)
    achievement.percentComplete = 99.9
    precondition(!achievement.isCompleted)
    achievement.percentComplete = 150
    precondition(achievement.isCompleted && achievement.percentComplete == 150)
    let copy = archived(achievement)
    precondition(copy.identifier == "id" && copy.percentComplete == 150 && copy.player == achievement.player)
    precondition(copy.lastReportedDate == achievement.lastReportedDate)
    var failures = 0
    GKAchievement.report([achievement]) { failures += isUnauthenticated($0) ? 1 : 0 }
    GKAchievement.loadAchievements { failures += $0 == nil && isUnauthenticated($1) ? 1 : 0 }
    precondition(failures == 0)
    wait("achievements") { failures == 2 }
}

func testScores() {
    let score = GKScore(leaderboardIdentifier: "best")
    precondition(score.value == 0 && score.rank == 0 && score.formattedValue == nil && score.player === GKLocalPlayer.local)
    score.value = 1_234_567
    score.context = .max
    let copy = archived(score)
    precondition(copy.leaderboardIdentifier == "best" && copy.value == 1_234_567 && copy.context == .max)
    var failed = false
    GKLeaderboard.submitScore(3, context: 0, player: GKLocalPlayer.local, leaderboardIDs: ["best"]) { failed = isUnauthenticated($0) }
    wait("a score") { failed }
}

func testLeaderboards() {
    let leaderboard = GKLeaderboard(players: [])
    precondition(leaderboard.timeScope == .allTime && leaderboard.playerScope == .global && leaderboard.range == NSRange(location: 1, length: 25))
    leaderboard.identifier = "q"
    leaderboard.range = NSRange(location: 1, length: 100)
    precondition(leaderboard.identifier == "q" && leaderboard.scores == nil && !leaderboard.isLoading)
    var failed = false
    leaderboard.loadEntries(for: .global, timeScope: .today, range: NSRange(location: 1, length: 5)) { own, entries, count, error in
        failed = own == nil && entries == nil && count == 0 && isUnauthenticated(error)
    }
    wait("entries") { failed }
}

func testMatches() {
    let request = GKMatchRequest()
    precondition(request.minPlayers == 2 && request.maxPlayers == 2 && request.playerGroup == 1 && request.playerAttributes == .max)
    precondition(GKMatchRequest.maxPlayersAllowedForMatch(of: .peerToPeer) == 16)
    var failures = 0
    GKMatchmaker.shared().findMatch(for: request) { failures += $0 == nil && isUnauthenticated($1) ? 1 : 0 }
    GKTurnBasedMatch.loadMatches { failures += $0 == nil && isUnauthenticated($1) ? 1 : 0 }
    wait("matches") { failures == 2 }
    let match = GKMatch()
    precondition(match.players.isEmpty && match.expectedPlayerCount == 0)
    do {
        try match.sendData(toAllPlayers: Data(), with: .reliable)
        preconditionFailure("sent to nobody")
    } catch { precondition((error as? GKError)?.code == .matchNotConnected) }
    let turns = GKTurnBasedMatch()
    precondition(turns.matchDataMaximumSize == 65536 && turns.exchangeDataMaximumSize == 1024 && turns.exchangeMaxInitiatedExchangesPerPlayer == 30)
}

func testActivities() {
    guard #available(macOS 26.0, *) else { return }
    precondition(GKGameActivity.validPartyCodeAlphabet.count == 20)
    precondition(GKGameActivity.isValidPartyCode("2345-6789") && !GKGameActivity.isValidPartyCode("ABCD-1234"))
    let definition = (NSClassFromString("GKGameActivityDefinition") as! NSObject.Type).init()
    let game = unsafeBitCast(definition, to: GKGameActivityDefinition.self)
    let activity = GKGameActivity(definition: game)
    precondition(activity.state == .initialized && activity.startDate == nil && activity.partyCode == nil && activity.makeMatchRequest() == nil)
    activity.start()
    let leaderboard = GKLeaderboard(players: [])
    leaderboard.identifier = "best"
    activity.setScore(on: leaderboard, to: 7, context: 2)
    let achievement = GKAchievement(identifier: "a")
    activity.setProgress(on: achievement, to: 40)
    precondition(activity.score(on: leaderboard)?.value == 7 && activity.leaderboardScores.first?.context == 2)
    precondition(activity.progress(on: achievement) == 40 && activity.achievements.first?.percentComplete == 40)
    activity.pause()
    precondition(activity.state == .paused && activity.duration >= 0)
    activity.end()
    precondition(activity.state == .ended && activity.endDate != nil)
    let party = try! GKGameActivity.start(definition: game, partyCode: "cc-ff")
    precondition(party.partyCode == "CC-FF" && party.state == .active)
    do {
        _ = try GKGameActivity.start(definition: game, partyCode: "nothing")
        preconditionFailure("an invalid code")
    } catch { precondition((error as? GKError)?.code == .invalidParameter) }
}

func testSessions() {
    var code: GKGameSessionError.Code?
    GKGameSession.load(withIdentifier: "x") { session, error in
        precondition(session == nil)
        code = (error as? GKGameSessionError)?.code
    }
    wait("a session") { code == .notAuthenticated }
}

final class Delegate: NSObject, GKGameCenterControllerDelegate, GKMatchmakerViewControllerDelegate {
    var finished = 0
    var error: Error?
    func gameCenterViewControllerDidFinish(_ controller: GKGameCenterViewController) { finished += 1 }
    func matchmakerViewControllerWasCancelled(_ controller: GKMatchmakerViewController) {}
    func matchmakerViewController(_ controller: GKMatchmakerViewController, didFailWithError error: Error) { self.error = error }
}

func testControllers() {
    let delegate = Delegate()
    let controller = GKGameCenterViewController(state: .achievements)
    controller.gameCenterDelegate = delegate
    precondition(controller.viewState == .achievements && controller.view.frame.width > 0)
    controller.viewDidAppear()
    let search = GKMatchmakerViewController(matchRequest: GKMatchRequest())!
    search.matchmakerDelegate = delegate
    search.viewDidAppear()
    precondition(delegate.finished == 0)
    wait("the delegates") { delegate.finished == 1 && isUnauthenticated(delegate.error) }
    precondition(!GKDialogController.shared().present(controller))
    GKAccessPoint.shared.isActive = true
    precondition(GKAccessPoint.shared.isActive && !GKAccessPoint.shared.isVisible)
}

testConstants()
testLocalPlayer()
testGuests()
testAchievements()
testScores()
testLeaderboards()
testMatches()
testActivities()
testSessions()
testControllers()
print("GameKit tests passed")
