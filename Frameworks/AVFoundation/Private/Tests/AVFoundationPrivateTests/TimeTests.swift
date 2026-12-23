import MediaCore
import Testing
@testable import AVFoundationPrivate

private func at(_ value: Int64, _ scale: Int32 = 10) -> MediaTime { MediaTime(value: value, timescale: scale) }
private func span(_ start: Int64, _ length: Int64) -> MediaTimeRange { MediaTimeRange(start: at(start), duration: at(length)) }

@Suite struct FrameTests {
    @Test func shapesFitTheirFrames() {
        let frame = Frame(x: 0, y: 0, width: 100, height: 100)
        #expect(frame.placing(width: 200, height: 100, .fit) == Frame(x: 0, y: 25, width: 100, height: 50))
        #expect(frame.placing(width: 200, height: 100, .fill) == Frame(x: -50, y: 0, width: 200, height: 100))
        #expect(frame.placing(width: 200, height: 100, .stretch) == frame)
    }
    @Test func sizesAreOnlyMadeSmaller() {
        let small = limitedSize(width: 400, height: 200, maximum: (100, 100))
        #expect(small.width == 100 && small.height == 50)
        let same = limitedSize(width: 40, height: 20, maximum: (100, 100))
        #expect(same.width == 40 && same.height == 20)
    }
}

@Suite struct RampTests {
    @Test func settingsHoldAndRampsMove() {
        var ramps = VolumeRamps()
        #expect(ramps.volume(at: at(5)) == 1)
        let isSet = ramps.set(0.5, at: at(0)), isRamped = ramps.ramp(from: 0.5, to: 0, over: span(10, 10))
        #expect(isSet && isRamped)
        #expect(ramps.volume(at: at(5)) == 0.5)
        #expect(abs(ramps.volume(at: at(15)) - 0.25) < 0.001)
        #expect(ramps.volume(at: at(30)) == 0)
        #expect(ramps.ramp(at: at(3))?.range == span(0, 10))
        #expect(ramps.ramp(at: at(30)) == nil)
    }
    @Test func rampsDoNotOverlap() {
        var ramps = VolumeRamps()
        let first = ramps.ramp(from: 0, to: 1, over: span(10, 10))
        let inside = ramps.set(1, at: at(15)), across = ramps.ramp(from: 0, to: 1, over: span(5, 10)), after = ramps.set(1, at: at(20))
        #expect(first && !inside && !across && after)
        #expect(ramps.ramps.count == 2)
    }
    @Test func aSettingReplacesOneAtTheSameTime() {
        var ramps = VolumeRamps()
        let first = ramps.set(1, at: at(0)), second = ramps.set(0.25, at: at(0))
        #expect(first && second && ramps.ramps.count == 1 && ramps.volume(at: at(1)) == 0.25)
    }
    @Test func rampsMoveWithWhatTheyAreFor() {
        var ramps = VolumeRamps()
        let isRamped = ramps.ramp(from: 0, to: 1, over: span(10, 10))
        #expect(isRamped && ramps.moved(by: at(-10)).ramps[0].range == span(0, 10))
    }
}

@Suite struct EditTests {
    private let media = EditSegment.Media(movie: 1, track: 1)
    private func list(_ length: Int64) -> EditList {
        var list = EditList()
        list.insert([EditSegment(media: media, source: span(0, length), target: span(0, length))], lasting: at(length), at: at(0))
        return list
    }
    @Test func insertingMovesWhatFollows() {
        var edits = list(20)
        edits.insert(list(10).segments, lasting: at(10), at: at(5))
        #expect(edits.duration == at(30))
        #expect(edits.segments.map(\.target.start) == [at(0), at(5), at(15)])
        #expect(edits.segments[2].source == span(5, 15))
        #expect(edits.fault == nil)
    }
    @Test func insertingPastTheEndLeavesAGap() {
        var edits = list(10)
        edits.insert(list(10).segments, lasting: at(10), at: at(20))
        #expect(edits.segments.count == 3)
        #expect(edits.segments.map { $0.media == nil } == [false, true, false])
        #expect(edits.duration == at(30))
    }
    @Test func removingJoinsTheRest() {
        var edits = list(20)
        edits.remove(span(5, 5))
        #expect(edits.duration == at(15) && edits.segments.count == 2 && edits.segments[1].source.start == at(10))
    }
    @Test func scalingChangesHowLongItTakes() {
        var edits = list(20)
        edits.scale(span(10, 10), to: at(20))
        #expect(edits.duration == at(30))
        #expect(edits.segments.last?.source == span(10, 10) && edits.segments.last?.target == span(10, 20))
        #expect(edits.segments.last?.sourceTime(at: at(20)).seconds == 1.5)
    }
    @Test func faultsAreFound() {
        var edits = EditList()
        edits.segments = [EditSegment(media: media, source: span(0, 10), target: span(5, 10))]
        #expect(edits.fault != nil)
        edits.segments = [EditSegment(media: media, source: span(0, 0), target: span(0, 10))]
        #expect(edits.fault != nil)
    }
}
