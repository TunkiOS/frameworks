import Foundation
import MediaCore
import MediaPlayback

/// Playback: the current time, the rate, looping, and what part is played.
extension Movie {
    /// What happens at the end of what is played.
    public enum LoopMode: Sendable {
        case none
        /// It starts again from the start.
        case loops
        /// It plays back the other way.
        case loopsBackAndForth
    }

    /// The part that is played: the preview, the selection when only that plays and there is
    /// one, or all of the movie.
    var playedRange: MovieTimeRange {
        let range = storedPreviewMode ? previewRange : storedPlaysSelection ? storedSelection : whole
        let clamped = range.clamped(to: duration, scale: timeScale)
        return clamped.isEmpty ? whole : clamped
    }

    /// Whether `task` has something to do.
    public var isTasking: Bool { plays }

    // MARK: Rate

    /// How fast it plays: 0 when stopped, 1 at its own rate, below zero backward.
    ///
    /// The engine plays from a thirty-second of a movie's rate to thirty-two times it. A
    /// rate past those is brought inside. A movie with nothing in it doesn't start.
    public var rate: Double {
        get { storedRate }
        set {
            guard newValue.isFinite, newValue != storedRate else { return }
            guard newValue != 0 else { return stop() }
            let size = min(max(abs(newValue), Player.rates.lowerBound), Player.rates.upperBound)
            let old = storedRate
            setRate(newValue < 0 ? -size : size, starts: true)
            if storedRate != old { post(.rateChanged) }
        }
    }

    private func setRate(_ rate: Double, starts: Bool) {
        let range = playedRange
        guard !range.isEmpty, loadState.rawValue >= LoadState.playable.rawValue else { return }
        storedRate = rate
        if starts {
            // From the end, or outside what is played, it starts over.
            let time = storedTime(whilePlaying: player)
            if rate > 0 ? time >= range.end || time < range.start : time <= range.start || time > range.end {
                move(to: rate > 0 ? range.start : range.end)
            }
        }
        run()
    }

    /// Has the player play at the rate, making one if there is none.
    private func run() {
        // It starts once it is active.
        guard storedActive else { return }
        do {
            let player = try player ?? makePlayer()
            self.player = player
            try player.setRate(storedRate)
            if !plays { player.play() }
            plays = true
            waitForPicture(anew: true)
        } catch {
            fail()
        }
    }

    private func makePlayer() throws -> Player {
        let laid = laidOut, options = Player.Options(preservesPitch: storedPreservesPitch)
        let player: Player
        everyPicture = storedPlaysEveryPicture ? EveryPictureClock(clock) : nil
        if let everyPicture {
            // Sound can't wait for pictures, and isn't played.
            player = try Player(timeline: laid, clock: everyPicture)
        } else if let output = makeOutput(), let audible = try? Player(timeline: laid, audioOutput: output, clock: clock, options: options) {
            player = audible
        } else {
            // Without anything to play its sound, a movie still plays.
            player = try Player(timeline: laid, clock: clock)
        }
        player.volume = storedVolume
        player.isMuted = storedMuted
        player.seek(to: storedTime.mediaTime)
        return player
    }

    /// Stops after something in the movie couldn't be read or decoded.
    private func fail() {
        storedTime = storedTime(whilePlaying: player)
        (player, plays) = (nil, false)
        guard storedRate != 0 else { return }
        storedRate = 0
        post(.rateChanged)
    }

    /// Plays at the rate the movie prefers.
    public func play() { rate = preferredRate == 0 ? 1 : preferredRate }

    public func stop() {
        guard storedRate != 0 else { return }
        halt()
        post(.rateChanged)
    }

    private func halt() {
        storedTime = storedTime(whilePlaying: player)
        player?.pause()
        (storedRate, plays) = (0, false)
    }

    /// Stops the player for a change, and returns what starts it again at the same time and
    /// rate, with a player for what the timeline is by then.
    func suspend() -> () -> Void {
        storedTime = storedTime(whilePlaying: player)
        let played = plays
        player?.pause()
        (player, pictures, plays, everyPicture, storedLinks) = (nil, nil, false, nil, nil)
        return { [unowned self] in
            guard played else { return }
            if duration > .zero { run() } else { stop() }
        }
    }

    // MARK: Time

    private func storedTime(whilePlaying player: Player?) -> MovieTime {
        guard plays, let player else { return storedTime }
        return MovieTime(player.currentTime).clamped(from: .zero, to: duration).scaled(to: timeScale)
    }

    /// Where playback is.
    public var currentTime: MovieTime {
        get { storedTime(whilePlaying: player) }
        set {
            let old = currentTime
            move(to: newValue)
            guard currentTime != old else { return }
            post(.timeChanged)
            post(.pictureChanged)
            noteChapter()
        }
    }

    private func move(to time: MovieTime) {
        storedTime = time.clamped(from: .zero, to: duration).scaled(to: timeScale)
        player?.seek(to: storedTime.mediaTime)
        waitForPicture(anew: true)
    }

    public func goToStart() { currentTime = playedRange.start }

    /// Goes to the end. Playback stops there, unless it loops.
    public func goToEnd() {
        let loops = loopMode != .none
        currentTime = playedRange.end
        if !loops { stop() }
    }

    public func goToPoster() { currentTime = posterTime }

    /// Goes to the next of the movie's start, the selection's ends and the movie's end, or
    /// the one before.
    public func goToSelectionPoint(forward: Bool) {
        let points = [whole.start, storedSelection.start, storedSelection.end, whole.end], time = currentTime
        if let point = forward ? points.filter({ $0 > time }).min() : points.filter({ $0 < time }).max() { currentTime = point }
    }

    /// Goes to the next picture, or the one before, and stops. Past the last one it stays.
    public func step(forward: Bool) {
        stop()
        let time = storedTime.mediaTime
        guard let reader = pictureReader()?.reader,
              let next = try? forward ? reader.pictureTime(after: time) : reader.pictureTime(before: time) else { return }
        // A picture's time between two of the movie's units is rounded up, to show it.
        let units = next.converted(to: Int32(clamping: timeScale), rounding: .towardPositiveInfinity)
        guard units.isNumeric else { return }
        currentTime = MovieTime(units)
    }

    /// Plays on: queues sound, moves to the next picture, and at the end of what is played
    /// loops or stops.
    public func task() {
        guard plays, let player else { return }
        do { _ = try player.update() } catch { return fail() }
        let range = playedRange, time = MovieTime(player.currentTime), forward = storedRate > 0
        let isDone = player.state == .ended || (forward ? time >= range.end : time <= range.start)
        if !isDone {
            waitForPicture()
            post(.pictureChanged)
            noteChapter()
            noteLink()
            return
        }
        switch loopMode {
        case .loops:
            move(to: forward ? range.start : range.end)
            restart(player)
        case .loopsBackAndForth:
            move(to: forward ? range.end : range.start)
            storedRate = -storedRate
            restart(player)
            post(.rateChanged)
        case .none:
            halt()
            move(to: forward ? range.end : range.start)
            post(.rateChanged)
            post(.pictureChanged)
            noteChapter()
            post(.ended)
        }
    }

    private func restart(_ player: Player) {
        do { try player.setRate(storedRate) } catch { return fail() }
        player.play()
        waitForPicture(anew: true)
        post(.pictureChanged)
        noteChapter()
    }

    /// Brings playback inside what is played, once that changed.
    func limitsChanged() {
        guard plays else { return }
        let range = playedRange, time = currentTime
        if time < range.start || time > range.end { currentTime = storedRate > 0 ? range.start : range.end }
    }

    // MARK: Every picture

    /// Whether each picture is shown however long that takes, without sound. When it isn't,
    /// those there is no time for are left out.
    public var playsEveryPicture: Bool {
        get { storedPlaysEveryPicture }
        set {
            guard newValue != storedPlaysEveryPicture else { return }
            let resume = suspend()
            storedPlaysEveryPicture = newValue
            resume()
        }
    }

    /// Lets the player go on to the next picture and no farther, once it is where it was let
    /// go to before, or at once.
    private func waitForPicture(anew: Bool = false) {
        guard plays, let player, let everyPicture else { return }
        if anew { everyPicture.goOn(for: .zero) } else if !everyPicture.isWaiting { return }
        let time = player.currentTime, forward = storedRate > 0
        guard let reader = pictureReader()?.reader,
              let next = try? forward ? reader.pictureTime(after: time) : reader.pictureTime(before: time) else { return everyPicture.goOn(for: nil) }
        // A little more, as a time rounded down would still be of the picture before.
        let seconds = abs((next - time).seconds / storedRate) + 0.00001
        everyPicture.goOn(for: MediaTime(seconds: seconds, timescale: 1_000_000))
    }

    // MARK: Being active

    /// Whether it plays on and is shown, as it is at first. While it isn't, its time stands
    /// still and its rate is kept, to go on with later.
    public var isActive: Bool {
        get { storedActive }
        set {
            guard newValue != storedActive else { return }
            if newValue {
                storedActive = true
                if storedRate != 0 { duration > .zero ? run() : stop() }
            } else {
                storedTime = storedTime(whilePlaying: player)
                player?.pause()
                (plays, storedActive) = (false, false)
            }
            post(.pictureChanged)
        }
    }

    // MARK: Settings

    /// How loud it plays, from 0 to 1.
    public var volume: Double {
        get { storedVolume }
        set {
            let value = newValue.isFinite ? min(max(newValue, 0), 1) : 1
            guard value != storedVolume else { return }
            storedVolume = value
            player?.volume = value
            post(.volumeChanged)
        }
    }

    /// Whether its sound isn't heard. The volume is kept.
    public var isMuted: Bool {
        get { storedMuted }
        set {
            guard newValue != storedMuted else { return }
            storedMuted = newValue
            player?.isMuted = newValue
            post(.volumeChanged)
        }
    }

    /// Whether sound keeps its pitch at another rate than its own. At first it doesn't: twice
    /// as fast is an octave higher.
    public var preservesPitch: Bool {
        get { storedPreservesPitch }
        set {
            guard newValue != storedPreservesPitch else { return }
            storedPreservesPitch = newValue
            do { try player?.setPreservesPitch(newValue) } catch { fail() }
        }
    }

    public var looping: LoopMode {
        get { loopMode }
        set {
            guard newValue != loopMode else { return }
            loopMode = newValue
            post(.loopModeChanged)
        }
    }

    public var playsSelectionOnly: Bool {
        get { storedPlaysSelection }
        set {
            storedPlaysSelection = newValue
            limitsChanged()
        }
    }

    /// Whether only the preview plays, with the tracks used in it.
    public var isInPreviewMode: Bool {
        get { storedPreviewMode }
        set {
            guard newValue != storedPreviewMode else { return }
            let resume = suspend()
            storedPreviewMode = newValue
            resume()
            limitsChanged()
            post(.pictureChanged)
        }
    }
}
