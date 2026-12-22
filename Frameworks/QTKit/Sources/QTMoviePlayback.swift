import AppKit
import QTKitPrivate

@objc(QTMovie_Time) @implementation
extension QTMovie {
    /// Plays once enough of the movie is there, which for most movies is at once.
    func autoplay() {
        if model.loadState == .loading { options.playsWhenLoaded = true } else { model.play() }
    }

    /// Plays from the current time at the rate the movie prefers. A movie at its end starts over.
    func play() { model.play() }

    func stop() { model.stop() }

    func currentTime() -> QTTime { QTTime(model.currentTime) }

    /// Goes to a time. A movie that plays goes on from there.
    func setCurrentTime(_ time: QTTime) { model.currentTime = time.movieTime }

    func gotoBeginning() { model.goToStart() }

    /// Goes to the end, and stops there unless the movie loops.
    func gotoEnd() { model.goToEnd() }

    /// Goes to the next of the selection's ends and the movie's end.
    func gotoNextSelectionPoint() { model.goToSelectionPoint(forward: true) }

    /// Goes to the last before now of the selection's ends and the movie's start.
    func gotoPreviousSelectionPoint() { model.goToSelectionPoint(forward: false) }

    func gotoPosterTime() { model.goToPoster() }

    /// Stops, and shows the next picture.
    func stepForward() { model.step(forward: true) }

    /// Stops, and shows the picture before.
    func stepBackward() { model.step(forward: false) }
}

@objc(QTMovie_PlaybackControl) @implementation
extension QTMovie {
    /// How fast the movie plays: 0 when stopped, below 0 backward.
    func rate() -> Float { Float(model.rate) }

    func setRate(_ rate: Float) { model.rate = Double(rate) }

    /// How loud it is, from 0 to 1.
    func volume() -> Float { Float(model.volume) }

    func setVolume(_ volume: Float) { model.volume = Double(volume) }

    func muted() -> Bool { model.isMuted }

    /// Silences the movie, or not, and keeps its volume.
    func setMuted(_ mute: Bool) { model.isMuted = mute }
}

@objc(QTMovie_Selection) @implementation
extension QTMovie {
    /// Selects a range, or the part of it that is in the movie.
    func setSelection(_ selection: QTTimeRange) { model.selection = selection.movieRange }

    func selectionStart() -> QTTime { QTTime(model.selection.start) }

    func selectionEnd() -> QTTime { QTTime(model.selection.end) }

    func selectionDuration() -> QTTime { QTTime(model.selection.duration) }
}

@objc(QTMovie_Delegate) @implementation
extension QTMovie {
    /// Who is asked about the movie. It isn't retained.
    func delegate() -> Any? { storedDelegate }

    func setDelegate(_ delegate: Any?) { storedDelegate = delegate as AnyObject? }
}

@objc(QTMovie_Threading) @implementation
extension QTMovie {
    /// Prepares a thread for movies. Nothing needs preparing.
    class func enterQTKitOnThread() {}

    /// The same, for parts of QuickTime that aren't safe on every thread. There are none.
    class func enterQTKitOnThreadDisablingThreadSafetyProtection() {}

    class func exitQTKitOnThread() {}

    /// Has the movie play on this thread's run loop, unless it is attached to another thread.
    func attachToCurrentThread() -> Bool { ticker.attach() }

    func detachFromCurrentThread() -> Bool { ticker.detach() }

    /// Whether the movie plays on by itself while its thread's run loop runs.
    func setIdling(_ state: Bool) { ticker.isIdling = state }

    func isIdling() -> Bool { ticker.isIdling }
}

@objc(QTMovie_Chapters) @implementation
extension QTMovie {
    func hasChapters() -> Bool { !model.chapters.isEmpty }

    func chapterCount() -> Int { model.chapters.count }

    /// A dictionary for each chapter, with its name and when it starts.
    func chapters() -> [Any] {
        model.chapters.map { [QTMovieChapterName: $0.title, QTMovieChapterStartTime: NSValue(qtTime: QTTime($0.start))] as [String: Any] }
    }

    /// Adds chapters from such dictionaries. When one has no name or time, or a time that
    /// isn't in the movie, none is added.
    ///
    /// The track they are for is chosen as they are written, whatever the attributes say.
    @objc(addChapters:withAttributes:error:)
    func addChapters(_ chapters: [Any], withAttributes attributes: [AnyHashable: Any]?, error errorPtr: NSErrorPointer) {
        requireEditable("addChapters:withAttributes:error:")
        let added = chapters.compactMap { entry -> Chapter? in
            guard let entry = entry as? [AnyHashable: Any], let title = entry[QTMovieChapterName] as? String,
                  let start = (entry[QTMovieChapterStartTime] as? NSValue)?.qtTime().movieTime, start >= .zero, start < model.duration else { return nil }
            return Chapter(title: title, start: start)
        }
        guard added.count == chapters.count else {
            errorPtr?.pointee = NSError(domain: NSOSStatusErrorDomain, code: Int(paramErr))
            return
        }
        model.add(added)
    }

    /// Takes the chapters out. True also when there were none.
    func removeChapters() -> Bool {
        requireEditable("removeChapters")
        model.removeChapters()
        return true
    }

    /// When a chapter starts, or an indefinite time for a number no chapter has.
    @objc(startTimeOfChapter:)
    func startTime(ofChapter chapterIndex: Int) -> QTTime {
        model.chapters.indices.contains(chapterIndex) ? QTTime(model.chapters[chapterIndex].start) : QTIndefiniteTime
    }

    /// The number, from 0, of the chapter at a time, or `NSNotFound` without chapters.
    @objc(chapterIndexForTime:)
    func chapterIndex(for time: QTTime) -> Int { model.chapterIndex(at: time.movieTime) ?? NSNotFound }
}

@objc(QTMovie_VisualSupport) @implementation
extension QTMovie {
    /// Works out the size of every video track for each aperture mode.
    func generateApertureModeDimensions() { model.tracks.forEach { $0.generateApertureDimensions() } }

    func removeApertureModeDimensions() { model.tracks.forEach { $0.removeApertureDimensions() } }
}
