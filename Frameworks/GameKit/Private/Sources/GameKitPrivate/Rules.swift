/// The limits of matches and leaderboards.
public enum GameRules {
    /// The kinds of match, with the values of `GKMatchType`.
    @frozen public enum MatchKind: Int, Sendable { case peerToPeer, hosted, turnBased }

    /// The most players that a kind of match may have, or 0 for an unknown kind.
    public static func mostPlayers(inMatchOfKind kind: Int) -> Int { MatchKind(rawValue: kind) == nil ? 0 : 16 }

    /// The most entries that a leaderboard gives at once.
    public static let longestLeaderboardRange = 100

    /// Why a leaderboard can't be asked for a range of entries, or nil if it can. The first entry has the rank 1.
    public static func problem(ofLeaderboardRange location: Int, _ length: Int) -> String? {
        guard location < 1 || length > longestLeaderboardRange || length < 0 else { return nil }
        return "Leaderboard range {\(location),\(length)} must have a location >= 1 and a range <= \(longestLeaderboardRange)"
    }

    /// Whether an achievement with this progress is complete.
    public static func isComplete(percent: Double) -> Bool { percent >= 100 }
}

/// The identifiers of a player that isn't signed in: a guest of the local player, or nobody that is known.
public enum PlayerIdentity {
    /// What an identifier is unique in.
    @frozen public enum Scope: Int, Sendable { case game, team }

    /// 64 hexadecimal digits that are always the same for a name in a scope.
    public static func identifier(for name: String, in scope: Scope) -> String {
        (0..<4).map { part -> String in
            var hash: UInt64 = 0xCBF2_9CE4_8422_2325
            for byte in "\(scope.rawValue)/\(part)/\(name)".utf8 { hash = (hash ^ UInt64(byte)) &* 0x100_0000_01B3 }
            hash ^= hash >> 29
            let digits = String(hash, radix: 16, uppercase: true)
            return String(repeating: "0", count: 16 - digits.count) + digits
        }.joined()
    }
}
