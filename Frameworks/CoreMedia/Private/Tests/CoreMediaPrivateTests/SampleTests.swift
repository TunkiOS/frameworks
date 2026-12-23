import Testing
@testable import CoreMediaPrivate

@Suite struct SampleTests {
    private func time(_ value: Int64, _ scale: Int32) -> MediaTime { MediaTime(value: value, scale: scale) }
    private func timing(_ duration: Int64, _ presentation: Int64, _ decode: Int64) -> MediaSampleTiming {
        MediaSampleTiming(duration: time(duration, 30), presentation: time(presentation, 30), decode: time(decode, 30))
    }
    /// Three samples with the same duration.
    private func even() throws -> MediaSampleTimings {
        try MediaSampleTimings(count: 3, entries: [MediaSampleTiming(duration: time(1, 30), presentation: time(10, 30), decode: .invalid)])
    }

    @Test func timings() throws {
        let each = try MediaSampleTimings(count: 3, entries: [timing(1, 12, 1), timing(2, 10, 2), timing(1, 11, 3)])
        #expect(each.duration == time(4, 30) && each.presentation == time(10, 30) && each.decode == time(1, 30))
        #expect(try each.timings(from: 1, count: 2).presentation == time(10, 30))
        let even = try even()
        #expect(even.duration == time(3, 30))
        #expect(try even.timing(at: 2).presentation == time(12, 30))
        #expect(throws: MediaSampleTimings.badCount) { try MediaSampleTimings(count: 3, entries: [timing(1, 1, 1), timing(1, 1, 1)]) }
        #expect(throws: MediaSampleTimings.outOfRange) { try even.timing(at: 3) }
        #expect(throws: MediaSampleTimings.missing) { try MediaSampleTimings(count: 3, entries: []).timing(at: 0) }
    }

    @Test func trimming() throws {
        let even = try even()
        let start = MediaSampleOutput(trimmedAtStart: time(1, 60)), end = MediaSampleOutput(trimmedAtEnd: time(1, 60))
        #expect(start.duration(of: even) == time(5, 60) && start.presentation(of: even) == time(21, 60))
        #expect(end.duration(of: even) == time(5, 60) && end.presentation(of: even) == time(10, 30))
        #expect(try start.entries(of: even).map(\.presentation) == [time(21, 60), time(11, 30), time(12, 30)])
        #expect(try end.entries(of: even).map(\.duration) == [time(1, 30), time(1, 30), time(1, 60)])
        #expect(MediaSampleOutput(speed: 2).duration(of: even) == time(50_000_000, 1_000_000_000))
    }

    @Test func outputBackwards() throws {
        let output = MediaSampleOutput(isReversed: true), even = try even()
        #expect(output.duration(of: even) == time(3, 30) && output.presentation(of: even) == time(13, 30))
    }

    @Test func sizes() throws {
        let each = try MediaSampleSizes(count: 3, entries: [20, 30, 50]), even = try MediaSampleSizes(count: 3, entries: [10])
        #expect(each.total == 100 && even.total == 30 && even.size(at: 2) == 10 && each.size(at: 5) == 0)
        #expect(try each.part(from: 1, count: 2).offset == 20 && even.part(from: 2, count: 1).offset == 20)
        #expect(throws: MediaSampleSizes.missing) { try MediaSampleSizes(count: 3, entries: []).part(from: 0, count: 1) }
    }

    // MARK: Queues

    private func queue(capacity: Int = 0, isSorted: Bool = false) -> MediaBufferQueue<Int64> {
        var questions = MediaBufferQueue<Int64>.Questions { MediaTime(value: $0, scale: 1) }
        questions.presentation = { MediaTime(value: $0 * 10, scale: 1) }
        if isSorted { questions.compare = { $0 < $1 ? -1 : $0 > $1 ? 1 : 0 } }
        return MediaBufferQueue(capacity: capacity, questions: questions)
    }

    @Test func queues() throws {
        let queue = queue(capacity: 5, isSorted: true)
        for number: Int64 in [5, 2, 9, 2, 7] { try queue.enqueue(number) }
        #expect(queue.all == [2, 2, 5, 7, 9] && queue.duration == time(25, 1) && queue.end == time(99, 1))
        #expect(queue.leastPresentation == time(20, 1) && queue.greatestPresentation == time(90, 1) && queue.leastDecode == .invalid)
        #expect(throws: MediaError(-12764)) { try queue.enqueue(1) }
        #expect(queue.dequeue() == 2)
        try queue.markEnd()
        #expect(throws: MediaError(-12763)) { try queue.enqueue(1) }
        #expect(queue.containsEnd && !queue.isAtEnd)
        #expect(try queue.reset() == [2, 5, 7, 9])
        #expect(!queue.containsEnd && queue.count == 0)
    }

    @Test func triggers() throws {
        let queue = queue()
        var fired = 0
        let token = queue.addTrigger(.countAbove(1)) { _ in
            fired += 1
            #expect(throws: MediaError(-12766)) { try queue.enqueue(1) }
        }
        try queue.enqueue(1)
        #expect(fired == 0 && !queue.testTrigger(token))
        try queue.enqueue(1)
        try queue.enqueue(1)
        #expect(fired == 1 && queue.testTrigger(token))
        try queue.removeTrigger(token)
        #expect(throws: MediaError(-12768)) { try queue.removeTrigger(token) }
        #expect(throws: MediaError(-12765)) { try MediaBufferQueue<Int64>.Condition(1, time: .invalid) }
        #expect(throws: MediaError(-12767)) { try MediaBufferQueue<Int64>.Condition(10, time: time(1, 1)) }
        #expect(throws: MediaError(-12767)) { try MediaBufferQueue<Int64>.Condition(1, count: 1) }
    }

    @Test func triggerOfTimesAfterReset() throws {
        let queue = queue()
        var fired = 0
        let token = queue.addTrigger(.leastPresentationChanged) { _ in fired += 1 }
        try queue.enqueue(5)
        #expect(fired == 1 && queue.testTrigger(token))
        try queue.reset()
        #expect(fired == 2 && !queue.testTrigger(token))
    }
}
