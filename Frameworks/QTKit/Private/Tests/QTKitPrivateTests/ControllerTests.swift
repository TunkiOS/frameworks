import Foundation
import Testing
@testable import QTKitPrivate

@Suite struct ControllerTests {
    private let all: ControllerButtons = [.volume, .step, .custom, .back, .zoom, .hotSpot, .translate]
    private func half(_ frame: MovieRect) -> (x: Double, y: Double) { (frame.x + frame.width / 2, frame.y + frame.height / 2) }

    /// A controller 200 points wide for the pictures, which last three seconds.
    private func controller(sound: Bool = false) throws -> MovieController {
        let movie = try sound ? Sample.both() : Sample.pictures()
        movie.makeOutput = { nil }
        return MovieController(movie: movie, bar: ControllerBar(width: 200))
    }

    private func press(_ controller: MovieController, _ part: ControllerPart) {
        let point = half(controller.bar.frames[part]!)
        controller.press(x: point.x, y: point.y)
    }

    /// Where a time is on a controller's line.
    private func x(_ controller: MovieController, _ seconds: Double) -> Double {
        controller.bar.position(of: Sample.seconds(seconds), in: controller.movie.duration)!
    }

    // MARK: Without a mouse

    @Test func parts() {
        let parts = MovieController.parts(of: ControllerBar(width: 480, buttons: all, showsResizeIndicator: true))
        #expect(parts.map(\.part) == [.volume, .play, .track, .back, .hotSpot, .translate, .zoomOut, .zoomIn, .custom, .stepBackward, .stepForward])
        #expect(parts.filter { $0.part.kind == .slider }.map(\.part) == [.volume, .track])
    }

    @Test func access() throws {
        let controller = try controller(sound: true), movie = controller.movie
        let track = try #require(controller.value(of: .track))
        #expect(track == (0, 3) && controller.value(of: .play) == nil)
        #expect(controller.setValue(1.5, of: .track) && movie.currentTime == Sample.seconds(1.5))
        #expect(controller.adjust(.track, up: true) && movie.currentTime == Sample.seconds(1.65))
        #expect(controller.setValue(99, of: .track) && movie.currentTime == movie.duration && movie.selection.isEmpty)
        #expect(controller.setValue(-1, of: .track) && movie.currentTime == .zero && !controller.setValue(.nan, of: .track))
        movie.isMuted = true
        #expect(controller.value(of: .volume)! == (0, 1))
        #expect(controller.adjust(.volume, up: true) && !movie.isMuted && abs(movie.volume - 0.1) < 0.001)
        #expect(controller.click(.stepForward) && movie.currentTime == Sample.seconds(1))
        #expect(controller.click(.stepBackward) && movie.currentTime == .zero)
        #expect(controller.click(.play) && movie.rate == 1)
        #expect(controller.click(.play) && movie.rate == 0)
        #expect(!controller.click(.custom) && !controller.click(.track) && !controller.setValue(1, of: .play) && !controller.adjust(.play, up: true))
        let silent = try self.controller()
        #expect(!silent.setValue(0.5, of: .volume) && !silent.adjust(.volume, up: false))
        #expect(MovieController.change(for: .rateChanged)! == (.play, .label) && MovieController.change(for: .volumeChanged)! == (.volume, .value))
        #expect(MovieController.change(for: .timeChanged)! == (.track, .value) && MovieController.change(for: .selectionChanged) == nil)
    }

    // MARK: Dragging

    @Test func dragged() throws {
        let movie = try Sample.pictures()
        #expect(Movie().draggedPart() == nil && Movie.loading().draggedPart() == nil)
        let whole = try #require(movie.draggedPart())
        #expect(whole !== movie && whole.duration == movie.duration)
        movie.selection = Sample.range(1, 1)
        let part = try #require(movie.draggedPart())
        movie.delete(movie.whole)
        #expect(part.duration == Sample.seconds(1) && whole.duration == Sample.seconds(3))
        #expect(try part.picture(at: .zero).isNear(Sample.green))
    }

    @Test func drops() throws {
        let controller = try controller(), middle = half(controller.bar.frames[.track]!), play = half(controller.bar.frames[.play]!)
        #expect(controller.drop(x: middle.x, y: -20, onBar: false) == .show)
        #expect(controller.drop(x: x(controller, 1), y: middle.y, onBar: true) == .insert(Sample.seconds(1)))
        #expect(controller.drop(x: play.x, y: play.y, onBar: true) == nil)
        controller.movie.isEditable = false
        #expect(controller.drop(x: middle.x, y: middle.y, onBar: true) == nil && controller.drop(x: 5, y: -20, onBar: false) == .show)
    }

    // MARK: Layout

    @Test func fitting() {
        let box = MovieRect(x: 10, y: 20, width: 200, height: 100)
        #expect(box.fitting(MovieSize(width: 64, height: 48)) == MovieRect(x: 43, y: 20, width: 133, height: 100))
        #expect(box.fitting(MovieSize(width: 400, height: 100)) == MovieRect(x: 10, y: 45, width: 200, height: 50))
        #expect(box.fitting(MovieSize(width: 2, height: 1)) == box)
        #expect(box.fitting(.zero) == box)
        let flat = MovieRect(x: 0, y: 0, width: 200, height: 0)
        #expect(flat.fitting(MovieSize(width: 64, height: 48)) == flat)
    }

    @Test func layout() {
        let bar = ControllerBar(width: 320)
        #expect(Set(bar.frames.keys) == [.volume, .play, .track, .stepBackward, .stepForward])
        let frames = ControllerBar(width: 480, buttons: all, showsResizeIndicator: true).frames
        #expect(Set(frames.keys) == Set(ControllerPart.allCases))
        // They fill the bar, one beside the other.
        let ordered = frames.values.sorted { $0.x < $1.x }
        #expect(ordered.first!.x == 0 && ordered.last!.x + ordered.last!.width == 480)
        for (left, right) in zip(ordered, ordered.dropFirst()) { #expect(left.x + left.width == right.x) }
        #expect(ordered.allSatisfy { $0.y == 0 && $0.height == 16 })
        #expect(frames[.volume]!.x < frames[.play]!.x && frames[.stepBackward]!.x < frames[.stepForward]!.x)
        #expect(Set(ControllerBar(width: 320, buttons: []).frames.keys) == [.play, .track])
    }

    @Test func narrowLayout() {
        // What doesn't fit is left out, and playing is the last to go.
        for width in stride(from: 0.0, through: 300, by: 1) {
            let bar = ControllerBar(width: width, buttons: all, showsResizeIndicator: true)
            #expect(bar.frames.values.allSatisfy { $0.x >= 0 && $0.x + $0.width <= width })
            #expect(bar.frames[.play] != nil || bar.frames.keys.allSatisfy { $0 == .track })
        }
        #expect(Set(ControllerBar(width: 70).frames.keys) == [.play, .track])
        #expect(ControllerBar(width: 0).frames.isEmpty && ControllerBar(width: -5).frames.isEmpty)
    }

    @Test func hits() {
        let bar = ControllerBar(width: 320, buttons: all, showsResizeIndicator: true)
        for (part, frame) in bar.frames {
            #expect(bar.part(atX: frame.x, y: 0) == part && bar.part(atX: frame.x + frame.width - 0.1, y: 15.9) == part)
        }
        for point in [(-1.0, 5.0), (320, 5), (5, -1), (5, 16)] { #expect(bar.part(atX: point.0, y: point.1) == nil) }
    }

    @Test func positions() {
        let bar = ControllerBar(width: 200), duration = MovieTime(value: 1800, scale: 600), track = bar.frames[.track]!
        #expect(bar.position(of: .zero, in: duration) == track.x + 5 && bar.position(of: duration, in: duration) == track.x + track.width - 5)
        #expect(bar.time(atX: track.x + track.width / 2, in: duration) == MovieTime(value: 900, scale: 600))
        #expect(bar.time(atX: -50, in: duration) == .zero && bar.time(atX: 900, in: duration) == duration)
        for value in stride(from: Int64(0), through: 1800, by: 150) {
            let time = MovieTime(value: value, scale: 600)
            #expect(bar.time(atX: bar.position(of: time, in: duration)!, in: duration) == time)
        }
        #expect(bar.position(of: .zero, in: .zero) == track.x + 5)
        #expect(ControllerBar(width: 8).time(atX: 4, in: duration) == nil)
        #expect(bar.volume(atY: 0) == 0 && bar.volume(atY: -500) == 1)
        for volume in [0, 0.25, 1] { #expect(abs(bar.volume(atY: bar.position(ofVolume: volume)) - volume) < 1e-9) }
    }

    // MARK: Mouse

    @Test func playButton() throws {
        let controller = try controller(), movie = controller.movie, point = half(controller.bar.frames[.play]!)
        press(controller, .play)
        #expect(controller.isHighlighted(.play) && movie.rate == 0)
        controller.release(x: point.x, y: point.y)
        #expect(movie.rate == 1 && controller.pressed == nil && !controller.isHighlighted(.play))
        // Let go elsewhere, it does nothing.
        press(controller, .play)
        controller.drag(x: 100, y: 8)
        #expect(!controller.isHighlighted(.play))
        controller.release(x: 100, y: 8)
        #expect(movie.rate == 1)
        press(controller, .play)
        controller.release(x: point.x, y: point.y)
        #expect(movie.rate == 0)
    }

    @Test func stepButtons() throws {
        let controller = try controller(), movie = controller.movie
        press(controller, .stepForward)
        #expect(movie.currentTime == Sample.seconds(1) && controller.repeats)
        controller.repeatPress(heldFor: 1)
        #expect(movie.currentTime == Sample.seconds(2))
        controller.drag(x: 0, y: 0)
        controller.repeatPress(heldFor: 1.1)
        #expect(movie.currentTime == Sample.seconds(2))
        controller.release(x: 0, y: 0)
        #expect(!controller.repeats)
        press(controller, .stepBackward)
        #expect(movie.currentTime == Sample.seconds(1))
        controller.repeatPress(heldFor: 4)
        #expect(movie.currentTime == .zero)
    }

    @Test func track() throws {
        let controller = try controller(), movie = controller.movie
        movie.play()
        #expect(controller.press(x: x(controller, 1.5), y: 8))
        #expect(movie.rate == 0 && movie.currentTime == Sample.seconds(1.5))
        controller.drag(x: x(controller, 2), y: 300)
        #expect(movie.currentTime == Sample.seconds(2))
        controller.drag(x: -100, y: 8)
        #expect(movie.currentTime == .zero)
        controller.release(x: x(controller, 0.5), y: 8)
        #expect(movie.rate == 1 && movie.selection.isEmpty)
        movie.stop()
        // Stopped before, it stays so.
        controller.press(x: x(controller, 1), y: 8)
        controller.release(x: x(controller, 1), y: 8)
        #expect(movie.rate == 0 && movie.currentTime == Sample.seconds(1))
    }

    @Test func selectingByDragging() throws {
        let controller = try controller(), movie = controller.movie
        movie.currentTime = Sample.seconds(1)
        controller.press(x: x(controller, 2), y: 8, extending: true)
        #expect(movie.selection == Sample.range(1, 1))
        controller.drag(x: x(controller, 2.5), y: 8)
        #expect(movie.selection == Sample.range(1, 1.5) && movie.currentTime == Sample.seconds(2.5))
        // Past where it started it goes the other way.
        controller.drag(x: x(controller, 0.5), y: 8)
        #expect(movie.selection == Sample.range(0.5, 0.5))
        controller.release(x: x(controller, 0.5), y: 8)
        // The near end of a selection moves, and the far one stays.
        movie.selection = Sample.range(1, 1)
        controller.press(x: x(controller, 0.5), y: 8, extending: true)
        controller.release(x: x(controller, 0.5), y: 8)
        #expect(movie.selection == Sample.range(0.5, 1.5))
        controller.press(x: x(controller, 1.5), y: 8, extending: true)
        controller.release(x: x(controller, 1.5), y: 8)
        #expect(movie.selection == Sample.range(0.5, 1))
        // Without Shift the selection is left alone.
        controller.press(x: x(controller, 2.5), y: 8)
        controller.release(x: x(controller, 2.5), y: 8)
        #expect(movie.selection == Sample.range(0.5, 1))
    }

    @Test func volumeButton() throws {
        let controller = try controller(sound: true), movie = controller.movie, point = half(controller.bar.frames[.volume]!)
        movie.isMuted = true
        #expect(controller.volumeSlider == nil)
        press(controller, .volume)
        let slider = try #require(controller.volumeSlider)
        #expect(slider.x == 0 && slider.y + slider.height == 0 && movie.volume == 1 && movie.isMuted)
        controller.drag(x: point.x, y: controller.bar.position(ofVolume: 0.25))
        #expect(abs(movie.volume - 0.25) < 1e-9 && !movie.isMuted)
        controller.release(x: point.x, y: -1000)
        #expect(movie.volume == 1 && controller.volumeSlider == nil)
    }

    @Test func whatIsEnabled() throws {
        let silent = try controller()
        #expect(silent.isEnabled(.play) && silent.isEnabled(.track) && silent.isEnabled(.stepForward) && !silent.isEnabled(.volume))
        #expect(!silent.press(x: 5, y: 5) && silent.pressed == nil)
        #expect(try controller(sound: true).isEnabled(.volume))
        let empty = MovieController(movie: Movie(), bar: ControllerBar(width: 480, buttons: all, showsResizeIndicator: true))
        for part in ControllerPart.allCases { #expect(!empty.isEnabled(part)) }
        #expect(!empty.press(x: 100, y: 5) && !empty.press(.playOrPause))
        empty.drag(x: 5, y: 5)
        empty.release(x: 5, y: 5)
    }

    // MARK: Keys

    @Test func keys() throws {
        let keys: [(UInt32, MovieController.Key)] = [(0x20, .playOrPause), (0xF700, .louder), (0xF701, .softer), (0xF702, .stepBackward), (0xF703, .stepForward), (0x7F, .delete)]
        for (character, key) in keys { #expect(MovieController.Key(character: character) == key) }
        #expect(MovieController.Key(character: 0x61) == nil)

        let controller = try controller(sound: true), movie = controller.movie
        #expect(controller.press(.playOrPause) && movie.rate == 1)
        #expect(controller.press(.playOrPause, heldFor: 1) && movie.rate == 1)
        #expect(controller.press(.playOrPause) && movie.rate == 0)
        movie.currentTime = .zero
        #expect(controller.press(.stepForward) && movie.currentTime == Sample.seconds(1))
        #expect(controller.press(.stepBackward) && movie.currentTime == .zero)
        controller.press(.softer)
        #expect(abs(movie.volume - 0.9) < 1e-9)
        for _ in 0..<3 { controller.press(.louder) }
        #expect(movie.volume == 1)
        #expect(!controller.press(.delete))
        #expect(MovieController.steps(heldFor: 2.9) == 1 && MovieController.steps(heldFor: 3.1) > 1)
    }

    @Test func selectingByKeys() throws {
        let controller = try controller(), movie = controller.movie
        movie.currentTime = Sample.seconds(1)
        controller.press(.stepForward, extending: true)
        #expect(movie.selection == Sample.range(1, 1))
        controller.press(.stepBackward, extending: true)
        #expect(movie.selection.isEmpty && movie.currentTime == Sample.seconds(1))
        controller.press(.stepBackward, extending: true)
        #expect(movie.selection == Sample.range(0, 1))
        // From elsewhere another selection starts.
        movie.currentTime = Sample.seconds(2)
        controller.press(.stepBackward, extending: true)
        #expect(movie.selection == Sample.range(1, 1))
    }
}

@Suite struct MovieCommandTests {
    private func tint(_ movie: Movie, _ seconds: Double) throws -> String {
        let color = try movie.picture(at: Sample.seconds(seconds)).color()
        return color.red > color.green && color.red > color.blue ? "r" : color.green > color.blue ? "g" : "b"
    }

    /// The color of each second of a movie.
    private func colors(_ movie: Movie) throws -> String {
        try (0..<Int((movie.duration.seconds ?? 0).rounded())).map { try tint(movie, Double($0) + 0.5) }.joined()
    }

    private func clip(_ start: Double, _ duration: Double) throws -> Movie { try Sample.pictures().movie(of: Sample.range(start, duration)) }

    @Test func currentFrame() throws {
        let movie = try Sample.pictures()
        #expect(movie.currentFrame == Sample.range(0, 1))
        movie.currentTime = Sample.seconds(1.5)
        #expect(movie.currentFrame == Sample.range(1, 1) && movie.editedRange == movie.currentFrame)
        movie.goToEnd()
        #expect(movie.currentFrame == Sample.range(2, 1))
        movie.selection = Sample.range(0.5, 1)
        #expect(movie.editedRange == Sample.range(0.5, 1))
        #expect(Movie().currentFrame.isEmpty)
        #expect(try Movie(opening: .data(Sample.sound(seconds: 1), name: "a.wav")).currentFrame.isEmpty)
    }

    @Test func validation() throws {
        let movie = try Sample.pictures()
        func allowed(_ editable: Bool = true, clip: Bool = false) -> Set<MovieCommand> {
            Set(MovieCommand.allCases.filter { movie.canPerform($0, isEditable: editable, hasClip: clip) })
        }
        let always: Set<MovieCommand> = [.goToBeginning, .goToEnd, .goToNextSelectionPoint, .goToPreviousSelectionPoint, .goToPosterFrame, .stepForward, .stepBackward, .copy, .selectAll]
        #expect(allowed(false, clip: true) == always.union([.play]))
        #expect(allowed() == always.union([.play, .cut, .delete, .trim]))
        #expect(allowed(clip: true) == always.union([.play, .cut, .delete, .trim, .paste, .add, .addScaled, .replace]))
        movie.isEditable = false
        #expect(allowed(clip: true) == always.union([.play]))
        movie.perform(.selectAll)
        movie.play()
        #expect(allowed() == always.union([.pause, .selectNone]))
        movie.stop()
        let empty = Movie()
        #expect(MovieCommand.allCases.filter { empty.canPerform($0, isEditable: true, hasClip: true) } == [.paste, .add, .addScaled, .replace])
        // The pasteboard isn't looked at for nothing.
        var isAsked = false
        func ask() -> Bool { isAsked = true; return true }
        let canPaste = movie.canPerform(.paste, isEditable: true, hasClip: ask()), canCopy = movie.canPerform(.copy, isEditable: true, hasClip: ask())
        #expect(!canPaste && canCopy && !isAsked)
    }

    @Test func playing() throws {
        let movie = try Sample.pictures()
        movie.makeOutput = { nil }
        movie.preferredRate = 2
        movie.perform(.play)
        #expect(movie.rate == 2)
        movie.rate = 1
        movie.perform(.play)
        #expect(movie.rate == 1)
        movie.perform(.pause)
        #expect(movie.rate == 0)
        movie.posterTime = Sample.seconds(2)
        movie.perform(.goToPosterFrame)
        #expect(movie.currentTime == Sample.seconds(2))
        movie.perform(.stepBackward)
        #expect(movie.currentTime == Sample.seconds(1))
        movie.perform(.goToNextSelectionPoint)
        #expect(movie.currentTime == movie.duration)
        movie.perform(.goToPreviousSelectionPoint)
        #expect(movie.currentTime == .zero)
        movie.perform(.goToEnd)
        movie.perform(.selectAll)
        #expect(movie.selection == movie.whole)
        movie.perform(.selectNone)
        #expect(movie.selection.isEmpty && movie.currentTime == movie.duration)
    }

    @Test func cutting() throws {
        let movie = try Sample.pictures()
        movie.selection = Sample.range(1, 1)
        #expect(try colors(#require(movie.perform(.copy))) == "g" && movie.selection == Sample.range(1, 1))
        #expect(try colors(#require(movie.perform(.cut))) == "g")
        #expect(try colors(movie) == "rb" && movie.selection.isEmpty && movie.currentTime == Sample.seconds(1))
        // Nothing is selected now, so it is the picture showing.
        #expect(try colors(#require(movie.perform(.delete))) == "b")
        #expect(try colors(movie) == "r")
        #expect(movie.perform(.cut) != nil && movie.perform(.cut) == nil && movie.duration == .zero)
    }

    @Test func pasting() throws {
        let movie = try Sample.pictures()
        movie.currentTime = Sample.seconds(1)
        movie.perform(.paste, clip: try clip(2, 1))
        #expect(try colors(movie) == "rbgb" && movie.selection == Sample.range(1, 1) && movie.currentTime == Sample.seconds(1))
        let empty = Movie()
        empty.perform(.paste, clip: try clip(0, 2))
        #expect(try colors(empty) == "rg")
        empty.perform(.paste)
        empty.perform(.paste, clip: Movie())
        #expect(try colors(empty) == "rg")
    }

    @Test func replacing() throws {
        let movie = try Sample.pictures()
        movie.selection = Sample.range(0, 1)
        movie.perform(.replace, clip: try clip(1, 2))
        #expect(try colors(movie) == "gbgb" && movie.selection == Sample.range(0, 2))
        movie.perform(.selectNone)
        movie.perform(.replace, clip: try clip(0, 1))
        #expect(try colors(movie) == "r")
        movie.perform(.replace, clip: movie)
        #expect(try colors(movie) == "r")
    }

    @Test func trimming() throws {
        let movie = try Sample.pictures()
        movie.selection = Sample.range(1, 2)
        movie.currentTime = Sample.seconds(2)
        movie.perform(.trim)
        #expect(try colors(movie) == "gb" && movie.selection.isEmpty && movie.currentTime == Sample.seconds(1))
        movie.perform(.trim)
        #expect(try colors(movie) == "b")
    }

    @Test func adding() throws {
        let sound = try Movie(opening: .data(Sample.sound(seconds: 2), name: "a.wav"))
        let movie = try Sample.pictures()
        movie.currentTime = Sample.seconds(1)
        movie.perform(.add, clip: sound)
        #expect(try colors(movie) == "rgb" && movie.tracks.count == 2 && movie.duration == Sample.seconds(3) && movie.selection == Sample.range(1, 2))
        let scaled = try Sample.pictures()
        scaled.selection = Sample.range(1, 1)
        scaled.perform(.addScaled, clip: sound)
        #expect(scaled.duration == Sample.seconds(3) && MovieTime(scaled.timeline[track: scaled.tracks[1].key]!.duration) == Sample.seconds(2))
        // Nothing to fit: it goes on past the end at its own length.
        scaled.perform(.selectNone)
        scaled.currentTime = Sample.seconds(2)
        scaled.perform(.addScaled, clip: sound)
        #expect(scaled.duration == Sample.seconds(4))
    }

    @Test func undoing() throws {
        let movie = try Sample.pictures(), track = movie.tracks[0], sound = try Movie(opening: .data(Sample.sound(seconds: 2), name: "a.wav"))
        movie.add([Chapter(title: "One", start: .zero), Chapter(title: "Two", start: Sample.seconds(2))])
        movie.selection = Sample.range(1, 2)
        movie.currentTime = Sample.seconds(2)
        let before = movie.editState, chapters = movie.chapters
        var edits = 0
        movie.addObserver { if $0 == .edited { edits += 1 } }
        movie.perform(.cut)
        movie.perform(.add, clip: sound)
        let after = movie.editState, added = movie.tracks.last!
        #expect(movie.tracks.count == 3)
        edits = 0
        movie.restore(before)
        #expect(edits == 1 && movie.tracks.count == 2 && movie.tracks[0] === track && track.movie === movie && added.movie == nil)
        #expect(try colors(movie) == "rgb" && movie.chapters == chapters && movie.selection == Sample.range(1, 2) && movie.currentTime == Sample.seconds(2))
        movie.restore(after)
        #expect(movie.tracks.count == 3 && added.movie === movie && movie.duration == Sample.seconds(3))
    }
}
