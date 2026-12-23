import Testing
@testable import CoreMediaPrivate

/// The expected numbers are what Core Media gives on macOS 27.0.
@Suite struct TimeTests {
    private func time(_ value: Int64, _ scale: Int32) -> MediaTime { MediaTime(value: value, scale: scale) }
    private func rounded(_ value: Int64, _ scale: Int32) -> MediaTime { MediaTime(value: value, scale: scale, flags: [.valid, .rounded]) }

    @Test func sums() {
        #expect(time(1, 2) + time(1, 3) == time(5, 6))
        #expect(time(1, 2) - time(1, 3) == time(1, 6))
        #expect(time(1, 30) + .positiveInfinity == .positiveInfinity)
        #expect(MediaTime.positiveInfinity + .negativeInfinity == .invalid)
        #expect(MediaTime.positiveInfinity - .negativeInfinity == .positiveInfinity)
        #expect(time(1, 1) + .indefinite == .indefinite)
        #expect(time(1, 1) + .invalid == .invalid)
        // Different epochs don't go together, but an epoch and none do.
        #expect(MediaTime(value: 1, scale: 1, epoch: 1) + MediaTime(value: 1, scale: 1, epoch: 2) == .invalid)
        #expect(MediaTime(value: 1, scale: 1, epoch: 1) + time(1, 1) == MediaTime(value: 2, scale: 1, epoch: 1))
    }

    @Test func order() {
        #expect(time(1, 2).compare(time(2, 4)) == 0)
        #expect(time(1, 3).compare(time(1, 2)) < 0)
        #expect(MediaTime(value: 0, scale: 1, epoch: 1).compare(time(100, 1)) > 0)
        let inOrder: [MediaTime] = [.negativeInfinity, .zero, .indefinite, .positiveInfinity, .invalid]
        for (first, second) in zip(inOrder, inOrder.dropFirst()) { #expect(first.compare(second) < 0 && second.compare(first) > 0) }
        #expect(MediaTime.minimum(time(1, 2), time(1, 3)) == time(1, 3) && MediaTime.maximum(time(1, 2), time(1, 3)) == time(1, 2))
        #expect(time(-3, 2).magnitude == time(3, 2) && MediaTime.negativeInfinity.magnitude == .positiveInfinity)
    }

    @Test func seconds() {
        #expect(MediaTime(seconds: 1.5, scale: 600) == time(900, 600))
        #expect(MediaTime(seconds: 1.0 / 3, scale: 10) == rounded(3, 10))
        #expect(MediaTime(seconds: 1, scale: 0) == .invalid)
        #expect(time(3, 2).seconds == 1.5)
        #expect(MediaTime.indefinite.seconds.isNaN && MediaTime.negativeInfinity.seconds == -.infinity)
    }

    @Test func rounding() {
        let half = time(1, 2), negative = time(-1, 2)
        #expect(half.converted(to: 1) == rounded(1, 1) && negative.converted(to: 1) == rounded(-1, 1))
        #expect(half.converted(to: 1, .towardZero) == rounded(0, 1) && negative.converted(to: 1, .awayFromZero) == rounded(-1, 1))
        #expect(half.converted(to: 1, .towardPositiveInfinity) == rounded(1, 1))
        #expect(negative.converted(to: 1, .towardPositiveInfinity) == rounded(0, 1))
        #expect(negative.converted(to: 1, .towardNegativeInfinity) == rounded(-1, 1))
        #expect(time(1, 30).converted(to: 600) == time(20, 600))
        #expect(time(.max, 1).converted(to: 2) == .positiveInfinity)
    }

    @Test func quickTimeRounding() {
        #expect(time(5, 3).converted(to: 2, .quickTime) == rounded(3, 2))
        #expect(time(1, 3).converted(to: 100, .quickTime) == rounded(34, 100))
        #expect(time(1, 3).converted(to: 1, .quickTime) == rounded(0, 1))
        #expect(time(-1, 3).converted(to: 1, .quickTime) == rounded(-1, 1))
        #expect(time(-5, 3).converted(to: 2, .quickTime) == rounded(-3, 2))
    }

    @Test func multiplying() {
        #expect(time(3, 30).multiplied(by: Int32(4)) == time(12, 30))
        #expect(time(.max, 1).multiplied(by: Int32(1)) == .positiveInfinity)
        #expect(time(.max - 1, 1).multiplied(by: Int32(1)) == time(.max - 1, 1))
        #expect(MediaTime.positiveInfinity.multiplied(by: Int32(-1)) == .negativeInfinity)
        #expect(time(3, 30).multiplied(by: 2.0) == time(6, 30))
        #expect(time(1, 2).multiplied(by: 0.5) == time(250_000_000, 1_000_000_000))
        #expect(time(1 << 51, 1).multiplied(by: 1.0) == rounded(1 << 51, 1))
        #expect(time(1, 1).multiplied(by: .nan) == .invalid && time(-1, 1).multiplied(by: .infinity) == .negativeInfinity)
    }

    @Test func multiplyingByRatio() {
        #expect(time(1, 30).multiplied(by: 1, over: 3) == time(1, 90))
        #expect(time(4, 30).multiplied(by: 2, over: 4) == time(4, 60))
        #expect(time(-1, 30).multiplied(by: 1, over: 0) == .negativeInfinity && time(0, 30).multiplied(by: 1, over: 0) == .invalid)
        // One of a later epoch is greater than nothing, even below 0.
        #expect(MediaTime(value: -1, scale: 30, epoch: 1).multiplied(by: 1, over: 0) == .positiveInfinity)
        // 1/2147483629 is less than a nanosecond, and rounds to none before the fraction is taken.
        let small = time(1, 2_147_483_629).multiplied(by: 2_147_483_587, over: 2_147_483_579)
        #expect(small == rounded(0, 1_000_000_000))
    }

    @Test func ranges() {
        let range = MediaTimeRange(start: time(1, 1), duration: time(4, 1)), other = MediaTimeRange(from: time(3, 1), to: time(8, 1))
        #expect(range.end == time(5, 1) && other.duration == time(5, 1))
        #expect(range.union(other).isEqual(to: MediaTimeRange(start: time(1, 1), duration: time(7, 1))))
        #expect(range.intersection(other).isEqual(to: MediaTimeRange(start: time(3, 1), duration: time(2, 1))))
        #expect(range.contains(time(1, 1)) && !range.contains(time(5, 1)) && !range.contains(other))
        #expect(range.clamp(time(9, 1)).compare(time(5, 1)) == 0 && range.fold(time(6, 1)).compare(time(2, 1)) == 0)
        let target = MediaTimeRange(start: time(10, 1), duration: time(8, 1))
        #expect(range.map(time(3, 1), to: target).compare(time(14, 1)) == 0 && range.mapDuration(time(1, 1), to: target).compare(time(2, 1)) == 0)
        #expect(!MediaTimeRange(uncheckedStart: .zero, duration: time(-1, 1)).isValid && !MediaTimeRange.invalid.isValid)
        #expect("\(time(3, 2))" == "{3/2 = 1.500}")
    }
}
