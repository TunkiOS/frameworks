import Foundation
import MediaCore

/// Alternate tracks: groups of which one track is used, as the same words in some languages.
extension Movie {
    /// Whether one track of each group is chosen by language and quality, as at first. When
    /// it isn't, the tracks are as the file or the program has them.
    public var choosesAlternates: Bool {
        get { storedChoosesAlternates }
        set {
            guard newValue != storedChoosesAlternates else { return }
            storedChoosesAlternates = newValue
            chooseAlternates()
        }
    }

    /// Enables one track of each group that is in use, and no other of the group.
    ///
    /// It is one in the first of the languages the group has, and of those the one of the
    /// highest quality. A group with none of the languages keeps to its enabled tracks.
    public func chooseAlternates(for languages: [String] = Locale.preferredLanguages) {
        guard storedChoosesAlternates else { return }
        let groups = Dictionary(grouping: tracks.filter { $0.alternateGroup != 0 && !$0.isChapterTrack }, by: \.alternateGroup)
        var changes: [(key: Int, isEnabled: Bool)] = []
        for group in groups.values where group.count > 1 && group.contains(where: \.isEnabled) {
            let spoken = languages.lazy.map(Self.language).compactMap { wanted in
                let speaking = group.filter { Self.language($0.language) == wanted }
                return wanted == nil || speaking.isEmpty ? nil : speaking
            }.first
            let candidates = spoken ?? group.filter(\.isEnabled)
            // The two upper bits are the quality; those below say for which depths of color.
            func rank(_ track: MovieTrack) -> (Int, Int) { (track.quality & 0xC0, track.isEnabled ? 1 : 0) }
            // Of equals the first is taken.
            guard let best = candidates.map(rank).max(by: <), let chosen = candidates.first(where: { rank($0) == best }) else { continue }
            changes += group.filter { $0.isEnabled != ($0 === chosen) }.map { ($0.key, !$0.isEnabled) }
        }
        guard !changes.isEmpty else { return }
        // Choosing isn't a change to the movie.
        let date = modification
        changeTimeline { for change in changes { $0[track: change.key]?.isEnabled = change.isEnabled } }
        modification = date
    }

    /// A language without its region and script, by its shortest code. Nil for none known.
    private static func language(_ identifier: String?) -> String? {
        guard let identifier, let code = Locale.Language(identifier: identifier).languageCode, code.identifier != "und" else { return nil }
        return code.identifier(.alpha2) ?? code.identifier
    }
}

extension MovieTrack {
    fileprivate var language: String? { movie?.timeline[track: key]?.language }
}
