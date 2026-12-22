import Testing
import QTKitPrivate

private func time(_ value: Int64, _ scale: Int64) -> MovieTime { MovieTime(value: value, scale: scale) }
private func same(_ left: MovieTime, _ value: Int64, _ scale: Int64) -> Bool {
    left.value == value && left.scale == scale && !left.isIndefinite
}

@Suite struct MovieTimeTests {
    @Test func aTimeWithoutAScaleIsIndefinite() {
        #expect(time(5, 0).isIndefinite && time(5, 0).value == 0 && time(5, 0).scale == 1)
        #expect(same(time(5, 600), 5, 600) && same(time(0, 0), 0, 1))
    }

    @Test func secondsRoundTrip() {
        #expect(MovieTime(seconds: 1.5).seconds == 1.5)
        #expect(MovieTime(seconds: -2.25).seconds == -2.25)
        #expect(MovieTime(seconds: .nan).isIndefinite && MovieTime(seconds: .infinity).isIndefinite)
        #expect(MovieTime(seconds: 1e300).value == .max && MovieTime(seconds: -1e300).value == .min)
        #expect(time(1, 4).seconds == 0.25)
        #expect(MovieTime.indefinite.seconds == nil)
    }

    @Test func scalingRoundsToTheNearestUnit() {
        #expect(same(time(1, 3).scaled(to: 600), 200, 600))
        #expect(same(time(35, 600).scaled(to: 30), 2, 30))
        #expect(same(time(-35, 600).scaled(to: 30), -2, 30))
        #expect(same(time(10, 600).scaled(to: 30), 1, 30))
        #expect(same(time(9, 600).scaled(to: 30), 0, 30))
        #expect(same(time(1 << 60, 1).scaled(to: 600), .max, 600))
        #expect(time(1, 30).scaled(to: 0).isIndefinite && MovieTime.indefinite.scaled(to: 30).isIndefinite)
    }

    @Test func comparisonIgnoresTheScale() {
        #expect(time(1, 2) == time(300, 600))
        #expect(time(1, 3) < time(1, 2))
        // These differ by less than a double can tell apart.
        #expect(time((1 << 62) - 1, 3) < time(1 << 62, 3))
        #expect(MovieTime.indefinite == .indefinite && time(.max, 1) < .indefinite)
    }

    @Test func arithmeticKeepsTheLeftScale() {
        #expect(same(time(1, 30) + time(20, 600), 2, 30))
        #expect(same(time(1, 600) + time(1, 30), 21, 600))
        #expect(same(time(1, 600) - time(1, 30), -19, 600))
        #expect(same(time(.max, 1) + time(1, 1), .max, 1))
        #expect(same(time(0, 1) - time(.min, 1), .max, 1))
        #expect((time(1, 30) + .indefinite).isIndefinite && (.indefinite - time(1, 30)).isIndefinite)
    }

    @Test func text() {
        #expect(time(0, 1).text == "0:00:00:00.00/1")
        #expect(time(-1501, 600).text == "-0:00:00:02.301/600")
        #expect(time(90061 * 600 + 7, 600).text == "1:01:01:01.07/600")
        #expect(time(400 * 86400, 1).text == "400:00:00:00.00/1")
        #expect(MovieTime.indefinite.text == nil)
    }

    @Test func readingText() throws {
        #expect(same(try #require(MovieTime(text: "0:00:00:02.301/600")), 1501, 600))
        #expect(same(try #require(MovieTime(text: "-0:00:00:02.301/600")), -1501, 600))
        #expect(same(try #require(MovieTime(text: "1:01:01:01.7/600")), 54_036_607, 600))
        #expect(same(try #require(MovieTime(text: "0:00:00:02.900/600")), 2100, 600))
        for text in ["02.15/30", "5", "5/30", "1:2:3", "", "garbage", "0:00:00:02:301/600", "1:2:3:4", "0:0:0:1.5",
                     "0:0:0:1.5/0", "0:0:0:+1.5/30", "9999999999999999:0:0:0.0/9999999999999"] {
            #expect(MovieTime(text: text) == nil, "\(text)")
        }
    }

    @Test func timecode() {
        #expect(timecodeText(hours: 1, minutes: 2, seconds: 3, frames: 4, dropsFrames: false) == "01:02:03:04")
        #expect(timecodeText(hours: -1, minutes: 2, seconds: 3, frames: 104, dropsFrames: true) == "-1:02:03;104")
    }
}

@Suite struct MovieTimeRangeTests {
    private let base = MovieTimeRange(start: time(0, 600), duration: time(1200, 600))

    @Test func theStartDecidesTheScale() {
        let range = MovieTimeRange(start: time(1, 600), duration: time(1, 30))
        #expect(same(range.duration, 20, 600) && same(range.end, 21, 600))
        let indefinite = MovieTimeRange(start: .indefinite, duration: time(1, 600))
        #expect(indefinite.start.isIndefinite && same(indefinite.duration, 1, 600))
    }

    @Test func containsTheStartButNotTheEnd() {
        #expect(base.contains(time(0, 1)) && base.contains(time(1199, 600)))
        #expect(!base.contains(time(2, 1)) && !base.contains(time(-1, 600)) && !base.contains(.indefinite))
        #expect(!MovieTimeRange(start: time(3, 1), duration: .zero).contains(time(3, 1)))
    }

    @Test func unionAndIntersection() {
        let later = MovieTimeRange(start: time(1, 1), duration: time(3, 1))
        #expect(base.union(later) == MovieTimeRange(start: time(0, 1), duration: time(4, 1)))
        #expect(later.union(base) == base.union(later))
        #expect(base.union(later).start.scale == 600 && later.union(base).start.scale == 1)
        #expect(base.intersection(later) == MovieTimeRange(start: time(1, 1), duration: time(1, 1)))
        let apart = MovieTimeRange(start: time(10, 1), duration: time(3, 1))
        #expect(base.union(apart) == MovieTimeRange(start: time(0, 1), duration: time(13, 1)))
        #expect(base.intersection(apart).duration == .zero)
        // Ranges that only touch share nothing.
        #expect(base.intersection(MovieTimeRange(start: time(2, 1), duration: time(3, 1))).duration == .zero)
    }

    @Test func text() throws {
        #expect(base.text == "0:00:00:00.00/600~0:00:00:02.00/600")
        #expect(MovieTimeRange(text: try #require(base.text)) == base)
        #expect(MovieTimeRange(text: "0:00:00:01.0/600") == MovieTimeRange(start: time(1, 1), duration: .zero))
        #expect(MovieTimeRange(text: "") == nil && MovieTimeRange(text: "0:0:0:1.0/6~x") == nil)
        #expect(MovieTimeRange(uncheckedStart: .indefinite, duration: .zero).text == nil)
    }
}
