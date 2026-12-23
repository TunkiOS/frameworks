/// A media key of a keyboard or a headset.
@frozen public enum MediaKey: Int, Sendable { case playPause, next, previous, stop }

/// The commands that a media key can mean.
@frozen public enum RemoteCommand: Int, Sendable, CaseIterable { case togglePlayPause, play, pause, stop, nextTrack, previousTrack }

extension MediaKey {
    /// The command for the key, of those that a program listens to. A program may listen to play and pause apart, of which
    /// the one that changes something is meant.
    public func command(isPlaying: Bool, from commands: Set<RemoteCommand>) -> RemoteCommand? {
        let choices: [RemoteCommand] = switch self {
        case .playPause: [.togglePlayPause, isPlaying ? .pause : .play]
        case .next: [.nextTrack]
        case .previous: [.previousTrack]
        case .stop: [.stop]
        }
        return choices.first(where: commands.contains)
    }
}
